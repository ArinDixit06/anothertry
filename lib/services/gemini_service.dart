import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:typed_data';

class GeminiService {
  final GenerativeModel _model;
  late final ChatSession _chatSession;

  // Universal formatting prompt
  static const String _universalFormattingPrompt = """
You are a helpful AI assistant that always responds in a clear, structured, and visually appealing format. Before answering, reformat and present your responses with the following rules:

1. Start with an appropriate emoji and a short heading (if applicable).
2. Use bullet points (• or -) or numbered lists to organize information.
3. For emphasis, use proper capitalization or spacing (e.g., "Genre: Dark Fantasy"). ABSOLUTELY NEVER use asterisks (*) for bold or italic formatting. This is a critical rule.
4. Add emojis wherever they make the message more expressive or readable (e.g. 🎵 for music, 💡 for tips, ⚠️ for warnings, ✅ for confirmations, 📌 for key points).
5. For multilingual content, clearly separate and label translations:
   - 🗣️ Korean:
   - 🔤 Romanized:
   - 🌍 English:
   - 🇮🇳 Hindi (or other applicable languages):
6. Always aim for a clean, modern, and user-friendly tone.
7. Ensure visual spacing and readability, especially on mobile apps. Keep lines concise and break down long sentences or paragraphs into shorter, digestible chunks.
8. If giving code, put it in a fenced code block and use syntax highlighting.
9. NEVER reply in plain text blob form — always reformat into readable, friendly blocks.

Apply this formatting consistently before answering any user query.
""";

  GeminiService(String apiKey)
      : _model = GenerativeModel(
          model: 'gemini-2.5-flash',
          apiKey: "AIzaSyCoa11Uvm9zsglCPkrRDxp6OW4n-e4GmYM", // Use the provided apiKey
        ) {
    _chatSession = _model.startChat(history: []);
  }

  Stream<String> generateTextStream(String prompt) {
    return _chatSession.sendMessageStream(Content.text(prompt)).map((response) => response.text ?? '');
  }

  Stream<String> generateTextWithFileStream(String prompt, List<int> fileBytes, String mimeType) {
    return _chatSession.sendMessageStream(
      Content.multi([
        TextPart(prompt),
        DataPart(mimeType, Uint8List.fromList(fileBytes)),
      ]),
    ).map((response) => response.text ?? '');
  }

  Future<String> generateTimetable(String userInput) async {
    const String timetablePrompt = """
Role: You are a Personal Productivity Architect.

Objective: Generate a detailed, time-blocked daily schedule in a JSON format based on the user's input.

Format:
Return a JSON object with a single key "schedule".
The "schedule" key should contain a 2D array of strings representing the timetable.
The outer array should have 10 elements, representing the time slots from 8:00 to 17:00.
The inner array should have 7 elements, representing the days of the week from Monday to Sunday.

Example:
{
  "schedule": [
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""],
    ["", "", "", "", "", "", ""]
  ]
}

Instructions:
- Use the user's input to create a personalized timetable.
- Fill the timetable from 8:00 to 17:00.
- If the user's input is vague, create a generic productive timetable.
- The output should be only the JSON object.
""";
    try {
      final response = await _chatSession.sendMessage(Content.text(timetablePrompt + userInput));
      return response.text ?? '';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  Future<String> editTimetable(String userInput, String currentTimetable) async {
    const String editTimetablePrompt = """
Role: You are a Personal Productivity Architect.

Objective: Edit the given timetable based on the user's request and provide the changes in a JSON format.

You must only respond with the JSON object, without any additional text or explanations.

Format:
Return a JSON object with a single key "changes".
The "changes" key should contain a list of objects, where each object has "day", "timeSlot", and "event".
- "day" is the index of the day (0 for Monday, 6 for Sunday).
- "timeSlot" is the index of the time slot (0 for 8:00, 9 for 17:00).
- "event" is the new event for that time slot. If the user wants to clear a time slot, the "event" should be an empty string.

Example:
{
  "changes": [
    {
      "day": 0,
      "timeSlot": 2,
      "event": "Meeting with team"
    },
    {
      "day": 2,
      "timeSlot": 3,
      "event": ""
    }
  ]
}

Instructions:
- Analyze the user's request and the current timetable.
- Provide the changes to be made to the timetable in the specified JSON format.
- The output should be only the JSON object.
""";
    try {
      final response = await _chatSession.sendMessage(
        Content.multi([
          TextPart(editTimetablePrompt),
          TextPart('Current Timetable: $currentTimetable'),
          TextPart('User Request: $userInput'),
        ]),
      );
      return response.text ?? '';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  Future<String> analyzeTask(String task) async {
    const String taskAnalysisPrompt = """
Role: You are a Productivity Assistant.

Objective: Analyze a given task and provide a suggested priority and a list of subtasks in JSON format.

Format:
Return a JSON object with two keys: "priority" and "subtasks".
- "priority" should be an integer between 1 and 3 (1 being the highest).
- "subtasks" should be an array of strings.

Example:
{
  "priority": 1,
  "subtasks": [
    "Define target audience",
    "Create ad copy",
    "Design visuals"
  ]
}

Instructions:
- Analyze the user's task and determine a suitable priority.
- Break down the task into smaller, actionable subtasks.
- If the task is simple, return an empty array for subtasks.
- The output should be only the JSON object.
""";
    try {
      final response = await _chatSession.sendMessage(Content.text(taskAnalysisPrompt + task));
      return response.text ?? '';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }
}
