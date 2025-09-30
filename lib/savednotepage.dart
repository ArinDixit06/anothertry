import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:anothertry/models/note.dart';
import 'AddNotePage.dart';

class SavedNotesPage extends StatefulWidget {
  const SavedNotesPage({super.key});

  @override
  State<SavedNotesPage> createState() => _SavedNotesPageState();
}

class _SavedNotesPageState extends State<SavedNotesPage> {
  final List<Note> _notes = [];
  final List<String> _folders = [];

  // 🔽 THIS IS THE CORRECTED FUNCTION 🔽
  void _openAddNotePage() async {
    print("Create Note button was pressed. Attempting to navigate...");
    final newNote = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddNotePage()),
    );

    if (newNote != null && newNote is Note) {
      setState(() => _notes.add(newNote));
    }
  }

  void _createFolder() {
    showDialog(
      context: context,
      builder: (ctx) {
        final folderController = TextEditingController();
        return AlertDialog(
          title: const Text("Create Folder"),
          content: TextField(
            controller: folderController,
            decoration: const InputDecoration(hintText: "Folder name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (folderController.text.trim().isNotEmpty) {
                  setState(() => _folders.add(folderController.text.trim()));
                }
                Navigator.pop(ctx);
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }

  void _openNoteDetail(Note note) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddNotePage(
          initialTitle: note.title,
          initialContent: note.content,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Notes"),
      ),
      body: _notes.isEmpty && _folders.isEmpty
          ? const Center(
              child: Text(
                "No notes or folders yet.\nTap + to create.",
                textAlign: TextAlign.center,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (_folders.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text("Folders",
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                ..._folders.map((f) => ListTile(
                      leading: const Icon(Icons.folder),
                      title: Text(f),
                    )),
                if (_notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 12),
                    child: Text("Notes",
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                ..._notes.map((n) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.note),
                        title: Text(n.title),
                        subtitle: Text(
                          _previewContent(n.content),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => _openNoteDetail(n),
                      ),
                    )),
              ],
            ),
      floatingActionButton: PopupMenuButton<String>(
        tooltip: "Add",
        onSelected: (value) {
          if (value == "note") {
            _openAddNotePage(); // This now calls the correct function
          } else if (value == "folder") {
            _createFolder();
          }
        },
        itemBuilder: (ctx) => [
          const PopupMenuItem(
            value: "note",
            child: ListTile(
              leading: Icon(Icons.note_add),
              title: Text("Create Note"),
            ),
          ),
          const PopupMenuItem(
            value: "folder",
            child: ListTile(
              leading: Icon(Icons.create_new_folder),
              title: Text("Create Folder"),
            ),
          ),
        ],
        child: FloatingActionButton(
          onPressed: () {}, // required but handled by PopupMenuButton
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  String _previewContent(String jsonContent) {
    try {
      final List<dynamic> delta = jsonDecode(jsonContent);
      final StringBuffer buffer = StringBuffer();
      for (var op in delta) {
        if (op["insert"] != null) buffer.write(op["insert"]);
      }
      return buffer.toString();
    } catch (_) {
      return "";
    }
  }
}