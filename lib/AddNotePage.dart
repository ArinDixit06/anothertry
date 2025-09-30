import 'dart:io';
import 'dart:convert';

import 'package:prod/models/note.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:enefty_icons/enefty_icons.dart';
import '../../services/gemini_service.dart'; // Import GeminiService

import '../theme.dart';
import 'PdfViewerPage.dart';
import 'package:prod/page_transition.dart';

import 'package:uuid/uuid.dart'; // Import uuid

class AddNotePage extends StatefulWidget {
  final Note? initialNote;

  const AddNotePage({super.key, this.initialNote});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final GeminiService _geminiService; // Declare GeminiService

  bool _isGenerating = false;
  String? _selectedPdfPath;

  final _backgroundColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialNote?.title);
    _contentController =
        TextEditingController(text: widget.initialNote?.content ?? '');
    _geminiService =
        GeminiService("YOUR_API_KEY"); // Initialize GeminiService with API key
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNoteToConsole() {
    debugPrint('Note saved (Plain Text):\n${_contentController.text}');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note saved to console (Plain Text)!')),
    );
  }

  void _loadNoteFromExample() {
    _contentController.text =
        "My Loaded Powerful Note\nThis note was loaded from a string.\n- Bullet point 1\n- Bullet point 2\n";
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note loaded from example data!')),
    );
  }

  void _clearEditor() {
    _contentController.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Editor cleared!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(EneftyIcons.arrow_left_4_outline),
            onPressed: () {
              if (!mounted) return;
              Navigator.pop(context);
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(EneftyIcons.clipboard_text_outline, size: 24),
              onPressed: _saveNoteToConsole,
            ),
            const SizedBox(width: 20),
            IconButton(
              icon: const Icon(EneftyIcons.document_download_outline, size: 24),
              onPressed: _loadNoteFromExample,
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: _isGenerating
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.primaryColor),
                      ),
                    )
                  : const Icon(EneftyIcons.magic_star_outline, size: 24),
              onPressed: _isGenerating ? null : _generateText,
              tooltip: 'Generate with AI',
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Title',
                    ),
                    maxLines: null,
                    style: const TextStyle(
                      fontFamily: 'Product Sans',
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Title cannot be empty';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 300,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _backgroundColor,
                      borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextFormField(
                      controller: _contentController,
                      maxLines: null,
                      expands: true,
                      decoration: const InputDecoration(
                        hintText: "Write your note here...",
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: 'Product Sans',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: _clearEditor,
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear Editor',
                      ),
                      IconButton(
                        onPressed: _saveNote,
                        icon: const Icon(Icons.save),
                        tooltip: 'Save Note',
                      ),
                      IconButton(
                        onPressed: _loadNoteFromExample,
                        icon: const Icon(Icons.folder_open),
                        tooltip: 'Load Example',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _generateText() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title to generate content.')),
      );
      return;
    }

    setState(() => _isGenerating = true);
    _contentController.clear();

    try {
      final prompt = _titleController.text;
      await _geminiService.generateTextStream(prompt).forEach((chunk) {
        if (chunk.isNotEmpty) {
          _contentController.text += chunk;
          _contentController.selection = TextSelection.fromPosition(
            TextPosition(offset: _contentController.text.length),
          );
        }
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Text generated successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating text: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _pickPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
      );

      if (result != null && result.files.isNotEmpty) {
        final filePath = result.files.single.path!;
        final fileName = result.files.single.name;
        final appDir = await getApplicationDocumentsDirectory();
        final newPath = '${appDir.path}/$fileName';
        await File(filePath).copy(newPath);

        if (!mounted) return;
        setState(() => _selectedPdfPath = newPath);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF selected: $fileName')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error selecting PDF: $e')),
      );
    }
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final String noteId = widget.initialNote?.id ?? const Uuid().v4();
      final newNote = Note(
        id: noteId,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context).pop(newNote);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving note: $e')),
      );
    }
  }
}
