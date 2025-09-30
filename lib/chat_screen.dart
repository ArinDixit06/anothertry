import 'dart:ui';
import 'package:anothertry/theme.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:anothertry/services/gemini_service.dart';
import 'package:file_picker/file_picker.dart'; // Import file_picker
import 'dart:io'; // Import dart:io for File operations
import 'package:anothertry/page_transition.dart'; // Import CustomPageTransition

class ChatMessage {
  final String text;
  final bool fromUser;
  final DateTime timestamp;
  final String? filePath; // Added filePath for attached files

  ChatMessage({required this.text, required this.fromUser, required this.timestamp, this.filePath});

  Map<String, dynamic> toJson() => {
        'text': text,
        'fromUser': fromUser,
        'timestamp': timestamp.toIso8601String(),
        'filePath': filePath, // Serialize filePath
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        text: json['text'],
        fromUser: json['fromUser'],
        timestamp: DateTime.parse(json['timestamp']),
        filePath: json['filePath'], // Deserialize filePath
      );
}

class ChatHistory {
  final List<ChatMessage> messages;
  final DateTime timestamp;

  ChatHistory({required this.messages, required this.timestamp});

  Map<String, dynamic> toJson() => {
        'messages': messages.map((m) => m.toJson()).toList(),
        'timestamp': timestamp.toIso8601String(),
      };

  factory ChatHistory.fromJson(Map<String, dynamic> json) => ChatHistory(
        messages: (json['messages'] as List)
            .map((m) => ChatMessage.fromJson(m))
            .toList(),
        timestamp: DateTime.parse(json['timestamp']),
      );
}

class ChatScreen extends StatefulWidget {
  final String? summary;

  const ChatScreen({super.key, this.summary});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Removed _loadLastChat() to ensure a new chat page on app reopen.
    // Users can access previous chats via the history button.
    if (widget.summary != null) {
      _messages.add(ChatMessage(text: widget.summary!, fromUser: false, timestamp: DateTime.now()));
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text;
    if (message.isEmpty) {
      return;
    }
    await _sendMessageWithFileContext(message, null);
  }

  Future<void> _sendMessageWithFileContext(String message, String? filePath) async {
    setState(() {
      _messages.add(ChatMessage(text: message, fromUser: true, timestamp: DateTime.now(), filePath: filePath));
      _isLoading = true;
    });
    _messageController.clear();

    final geminiService = Provider.of<GeminiService>(context, listen: false);
    // final timeTableState = Provider.of<TimeTableState>(context, listen: false); // Removed as timetable logic is refactored
    // final currentTimetable = jsonEncode(timeTableState.schedule); // Removed
    // final isScheduleEmpty = timeTableState.schedule.every((row) => row.every((cell) => cell.isEmpty)); // Removed

    try {
      String fullPrompt = message;
      String currentResponse = '';

      Stream<String> responseStream;

      if (filePath != null) {
        final file = File(filePath);
        final fileBytes = await file.readAsBytes();
        final mimeType = _getMimeType(filePath);
        responseStream = geminiService.generateTextWithFileStream(fullPrompt, fileBytes, mimeType);
      } else {
        // Timetable related prompts are no longer handled directly here due to refactoring.
        // If AI timetable generation/editing is needed, it will require a new implementation
        // that interacts with the new Event model and TimeTableState.
        responseStream = geminiService.generateTextStream(fullPrompt);
      }

      // Add an empty message to display the streaming response
      _messages.add(ChatMessage(text: '', fromUser: false, timestamp: DateTime.now()));

      await for (var chunk in responseStream) {
        currentResponse += chunk;
        setState(() {
          // Create a new ChatMessage with updated text and replace the last one
          // Create a new ChatMessage with updated text and replace the last one
          // This is necessary because ChatMessage properties are final.
          _messages[_messages.length - 1] = ChatMessage(
            text: _formatGeminiResponse(currentResponse),
            fromUser: _messages.last.fromUser,
            timestamp: _messages.last.timestamp,
            filePath: _messages.last.filePath,
          );
        });
      }

      setState(() {
        _isLoading = false;
      });
      _saveChatHistory();
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(text: 'Error: ${e.toString()}', fromUser: false, timestamp: DateTime.now()));
        _isLoading = false;
      });
    }
  }

  String _formatGeminiResponse(String rawResponse) {
    // Remove all asterisks
    String cleanedResponse = rawResponse.replaceAll('*', '');

    // The prompt also mentions "Do not use Markdown-style bold or italic formatting (i.e., no **bold** or *italic*).
    // Instead, use proper capitalization or spacing for emphasis".
    // Since we've removed all asterisks, this implicitly handles the markdown bold/italic.
    // Capitalization/spacing for emphasis is something the AI generating the response should handle,
    // but by removing asterisks, we ensure no markdown formatting remains.

    // Retain structure using bullet points, line breaks, and emojis where appropriate.
    // Line breaks and emojis are naturally retained by replaceAll.
    // Bullet points (if not using asterisks, e.g., hyphens or actual bullet characters)
    // will also be retained.

    return cleanedResponse;
  }

  String _getMimeType(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return 'application/pdf';
      case 'txt':
        return 'text/plain';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      default:
        return 'application/octet-stream'; // Generic binary type
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'txt', 'docx'],
    );

    if (result != null && result.files.single.path != null) {
      String filePath = result.files.single.path!;
      String fileName = result.files.single.name;
      _sendMessageWithFileContext("Please analyze the attached file: $fileName", filePath);
    }
  }

  // Removed _parseResponse as it was tightly coupled with the old timetable structure.
  // If AI response parsing for events is needed, it will require a new implementation.
  // void _parseResponse(String response) {
  //   print('AI Response: $response');
  //   bool isTimetableRelated = _messages.last.fromUser && _messages.last.text.toLowerCase().contains('timetable');
  //   try {
  //     String cleanedResponse = response.replaceAll('```json', '').replaceAll('```', '').trim();
  //     final decoded = jsonDecode(cleanedResponse);
  //     final timeTableState = Provider.of<TimeTableState>(context, listen: false);
  //
  //     if (decoded is Map<String, dynamic> && decoded.containsKey('schedule')) {
  //       final schedule = decoded['schedule'];
  //       if (schedule is List) {
  //         final newSchedule = schedule
  //             .map((row) => List<String>.from(row as List))
  //             .toList();
  //         timeTableState.setSchedule(newSchedule);
  //       }
  //     } else if (decoded is Map<String, dynamic> && decoded.containsKey('changes')) {
  //       final changes = decoded['changes'];
  //       if (changes is List) {
  //         for (final change in changes) {
  //           final day = change['day'] as int;
  //           final timeSlot = change['timeSlot'] as int;
  //           final event = change['event'] as String;
  //           timeTableState.updateSchedule(timeSlot, day, event);
  //         }
  //       }
  //     }
  //   } catch (e) {
  //     print('Error parsing AI response: $e');
  //     if (isTimetableRelated) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Failed to parse timetable from AI response.'),
  //         ),
  //       );
  //     }
  //   }
  // }

  Future<void> _saveChatHistory() async {
    if (_messages.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final history = ChatHistory(messages: List.from(_messages), timestamp: DateTime.now());
      final historyJson = jsonEncode(history.toJson());
      final historyList = prefs.getStringList('chat_history') ?? [];
      // Remove the oldest chat if the list exceeds a certain size (e.g., 20)
      if (historyList.length >= 20) {
        historyList.removeAt(0);
      }
      historyList.add(historyJson);
      await prefs.setStringList('chat_history', historyList);
    }
  }

  Future<void> _loadLastChat() async {
    final prefs = await SharedPreferences.getInstance();
    final historyList = prefs.getStringList('chat_history') ?? [];
    if (historyList.isNotEmpty) {
      final lastChatJson = historyList.last;
      final lastChat = ChatHistory.fromJson(jsonDecode(lastChatJson));
      setState(() {
        _messages.addAll(lastChat.messages);
      });
    }
  }

  void _startNewChat() async {
    await _saveChatHistory(); // Save current chat before starting a new one
    setState(() {
      _messages.clear();
      _isLoading = false;
    });
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              child: Icon(Icons.person, color: Theme.of(context).colorScheme.onSecondary),
            ),
            const SizedBox(width: AppTheme.baseline / 2),
            Text(
              'Chat',
              style: Theme.of(context).appBarTheme.titleTextStyle, // Use theme's titleTextStyle
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: Theme.of(context).colorScheme.onSurface), // New chat button
            onPressed: _startNewChat,
            tooltip: 'New Chat',
          ),
          IconButton(
            icon: Icon(Icons.history, color: Theme.of(context).colorScheme.onSurface),
            onPressed: () {
              Navigator.push(
                context,
                CustomPageTransition(child: const SavedChatsPage()),
              );
            },
            tooltip: 'Chat History',
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Theme.of(context).colorScheme.onSurface),
            onSelected: (String result) {
              switch (result) {
                case 'archive':
                // Implement archive chat
                  break;
                case 'clear':
                // Implement clear chat
                  break;
                case 'settings':
                // Implement chat settings
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'archive',
                child: Text('Archive Chat', style: Theme.of(context).textTheme.bodyMedium),
              ),
              PopupMenuItem<String>(
                value: 'clear',
                child: Text('Clear Chat', style: Theme.of(context).textTheme.bodyMedium),
              ),
              PopupMenuItem<String>(
                value: 'settings',
                child: Text('Chat Settings', style: Theme.of(context).textTheme.bodyMedium),
              ),
            ],
          ),
        ],
        // flexibleSpace and elevation removed to use theme's AppBarTheme
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 100,
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                        ),
                        const SizedBox(height: AppTheme.gutter), // Use AppTheme.gutter
                        Text(
                          'Start a conversation to get things done!',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppTheme.baseline),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return Align(
                        alignment: message.fromUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: message.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: AppTheme.baseline / 4), // Consistent vertical margin
                              padding: const EdgeInsets.all(AppTheme.baseline),
                              decoration: BoxDecoration(
                                color: message.fromUser
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(AppTheme.cornerRadius),
                                  topRight: Radius.circular(AppTheme.cornerRadius),
                                  bottomLeft: message.fromUser ? Radius.circular(AppTheme.cornerRadius) : Radius.circular(AppTheme.cornerRadius / 2),
                                  bottomRight: message.fromUser ? Radius.circular(AppTheme.cornerRadius / 2) : Radius.circular(AppTheme.cornerRadius),
                                ),
                                boxShadow: [ // Add subtle shadow to chat bubbles
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (message.filePath != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: AppTheme.baseline / 2),
                                      child: Text(
                                        '📎 ${message.filePath!.split('/').last}',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: message.fromUser
                                                  ? Theme.of(context).colorScheme.onPrimary.withOpacity(0.8)
                                                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                                              fontStyle: FontStyle.italic,
                                            ),
                                      ),
                                    ),
                                  Text(
                                    message.text,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          color: message.fromUser
                                              ? Theme.of(context).colorScheme.onPrimary
                                              : Theme.of(context).colorScheme.onSurface,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                left: message.fromUser ? 0 : AppTheme.baseline,
                                right: message.fromUser ? AppTheme.baseline : 0,
                                bottom: AppTheme.baseline / 2,
                              ),
                              child: Text(
                                '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: _buildMessageComposer(),
          ),
          if (_isLoading)
            AnimatedOpacity(
              opacity: _isLoading ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.baseline), // Use AppTheme.baseline
                child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
              ),
            ),
        ],
      ),
      // Removed floatingActionButton as it's now in the AppBar
    );
  }

  Widget _buildMessageComposer() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.baseline, vertical: AppTheme.baseline / 2), // Adjusted vertical padding
        margin: const EdgeInsets.all(AppTheme.baseline), // Add margin for spacing from screen edges
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface, // Use theme surface color
          borderRadius: BorderRadius.circular(AppTheme.cornerRadius), // Use AppTheme.cornerRadius
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3), // Darker shadow for dark theme
              blurRadius: 12, // Increased blur for softer shadow
              offset: const Offset(0, 6), // Adjust offset for shadow direction
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton( // Attachment icon
              icon: Icon(Icons.attach_file, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
              onPressed: _pickFile, // Link to _pickFile method
              tooltip: 'Attach File',
            ),
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration.collapsed( // Use InputDecoration.collapsed for minimal styling
                  hintText: 'Type a message...',
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                ),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
            IconButton( // Voice input icon
              icon: Icon(Icons.mic, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
              onPressed: () {
                // Implement voice input functionality
              },
              tooltip: 'Voice Input',
            ),
            IconButton(
              icon: Icon(Icons.send_rounded, color: Theme.of(context).colorScheme.primary), // Bolder send icon
              onPressed: _sendMessage,
              tooltip: 'Send Message',
            ),
          ],
        ),
      ),
    );
  }
}

class SavedChatsPage extends StatefulWidget {
  const SavedChatsPage({super.key});

  @override
  State<SavedChatsPage> createState() => _SavedChatsPageState();
}

class _SavedChatsPageState extends State<SavedChatsPage> {
  List<ChatHistory> _chatHistory = [];

  @override
  void initState() {
    super.initState();
    _loadChatHistory();
  }

  Future<void> _loadChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyList = prefs.getStringList('chat_history') ?? [];
    setState(() {
      _chatHistory = historyList
          .map((h) => ChatHistory.fromJson(jsonDecode(h)))
          .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Sort by timestamp, newest first
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Saved Chats', style: Theme.of(context).appBarTheme.titleTextStyle), // Use theme's titleTextStyle
        // backgroundColor and foregroundColor removed to use theme's AppBarTheme
      ),
      body: _chatHistory.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_toggle_off,
                    size: 100,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                  ),
                  const SizedBox(height: AppTheme.gutter), // Use AppTheme.gutter
                  Text(
                    'No saved chats yet!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppTheme.baseline),
              itemCount: _chatHistory.length,
              itemBuilder: (context, index) {
                final history = _chatHistory[index];
                final firstMessage = history.messages.isNotEmpty
                    ? history.messages.first.text
                    : 'Empty Chat';
                return Card(
                  // Card styling now inherited from AppTheme.darkTheme.cardTheme
                  child: ListTile(
                    title: Text(
                      firstMessage.length > 50
                          ? '${firstMessage.substring(0, 50)}...'
                          : firstMessage,
                      style: Theme.of(context).textTheme.titleMedium, // Use theme text style
                    ),
                    subtitle: Text(
                      '${history.timestamp.toLocal().toString().split('.')[0]}', // Display full timestamp
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)), // Use theme text style
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        CustomPageTransition(
                          child: ChatDetailPage(history: history),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class ChatDetailPage extends StatelessWidget {
  final ChatHistory history;

  const ChatDetailPage({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              child: Icon(Icons.person, color: Theme.of(context).colorScheme.onSecondary),
            ),
            const SizedBox(width: AppTheme.baseline / 2),
            Expanded( // Use Expanded to prevent overflow if title is long
              child: Text(
                'Chat from ${history.timestamp.toLocal().toString().split(' ')[0]}', // Display date
                style: Theme.of(context).appBarTheme.titleTextStyle, // Use theme's titleTextStyle
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Theme.of(context).colorScheme.onSurface),
            onSelected: (String result) {
              // Handle menu item selection (e.g., archive, clear chat)
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'archive',
                child: Text('Archive Chat', style: Theme.of(context).textTheme.bodyMedium),
              ),
              PopupMenuItem<String>(
                value: 'clear',
                child: Text('Clear Chat', style: Theme.of(context).textTheme.bodyMedium),
              ),
            ],
          ),
        ],
        // flexibleSpace and elevation removed to use theme's AppBarTheme
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.baseline),
        itemCount: history.messages.length,
        itemBuilder: (context, index) {
          final message = history.messages[index];
          return Align(
            alignment:
                message.fromUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: message.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: AppTheme.baseline / 4), // Consistent vertical margin
                  padding: const EdgeInsets.all(AppTheme.baseline),
                  decoration: BoxDecoration(
                    color: message.fromUser
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(AppTheme.cornerRadius),
                      topRight: Radius.circular(AppTheme.cornerRadius),
                      bottomLeft: message.fromUser ? Radius.circular(AppTheme.cornerRadius) : Radius.circular(AppTheme.cornerRadius / 2),
                      bottomRight: message.fromUser ? Radius.circular(AppTheme.cornerRadius / 2) : Radius.circular(AppTheme.cornerRadius),
                    ),
                    boxShadow: [ // Add subtle shadow to chat bubbles
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: message.fromUser
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: message.fromUser ? 0 : AppTheme.baseline,
                    right: message.fromUser ? AppTheme.baseline : 0,
                    bottom: AppTheme.baseline / 2,
                  ),
                  child: Text(
                    '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
