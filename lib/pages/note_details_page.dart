import 'package:flutter/material.dart';
import 'package:anothertry/models/note.dart';
import 'package:anothertry/theme.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:anothertry/widgets/editor.dart';

class NoteDetailsPage extends StatefulWidget {
  final Note note;
  final int index; // Index in the list, if applicable

  const NoteDetailsPage({super.key, required this.note, required this.index});

  @override
  State<NoteDetailsPage> createState() => _NoteDetailsPageState();
}

class _NoteDetailsPageState extends State<NoteDetailsPage> {
  late TextEditingController _controller;
  bool _isKeyboardVisible = false;

  bool isBold = false;
  bool isItalic = false;
  bool isUnderlined = false;

  FontWeight _fontWeight = FontWeight.normal;
  FontStyle _fontStyle = FontStyle.normal;
  TextAlign _textAlign = TextAlign.left; // Default alignment

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.note.content);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (_isKeyboardVisible) {
      FocusScope.of(context).unfocus();
    }
  }

  void _updateTextAlign(TextAlign align) {
    setState(() {
      _textAlign = align;
    });
  }

  void _toggleBold() {
    final text = _controller.text;
    final selection = _controller.selection;

    final selectedText = text.substring(selection.start, selection.end);

    setState(() {
      isBold = !isBold;
      _fontWeight = isBold ? FontWeight.bold : FontWeight.normal;

      _controller.text = text.replaceRange(
        selection.start,
        selection.end,
        selectedText,
      );

      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: selection.start + selectedText.length),
      );
    });
  }

  void _toggleItalic() {
    final text = _controller.text;
    final selection = _controller.selection;

    final selectedText = text.substring(selection.start, selection.end);

    setState(() {
      isItalic = !isItalic;
      _fontStyle = isItalic ? FontStyle.italic : FontStyle.normal;

      _controller.text = text.replaceRange(
        selection.start,
        selection.end,
        selectedText,
      );

      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: selection.start + selectedText.length),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(EneftyIcons.arrow_left_4_outline),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            actions: const [
              Icon(EneftyIcons.clipboard_text_outline, size: 24),
              SizedBox(width: 20),
              Icon(EneftyIcons.heart_outline, size: 24),
              SizedBox(width: 20),
              Icon(EneftyIcons.document_download_outline, size: 24),
              SizedBox(width: 16),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.note.title,
                    style: const TextStyle(
                      fontFamily: 'Product Sans',
                      fontSize: 40,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextField(
                    textAlign: _textAlign,
                    controller: _controller,
                    keyboardType: TextInputType.multiline,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                    ),
                    maxLines: null,
                    style: TextStyle(
                      fontFamily: 'Product Sans',
                      fontSize: 17,
                      fontWeight: _fontWeight,
                      fontStyle: _fontStyle,
                    ),
                    onChanged: (value) {
                      _controller.text = value;
                    },
                    onTap: () {
                      setState(() {
                        _isKeyboardVisible = true;
                      });
                    },
                    onEditingComplete: () {
                      setState(() {
                        _isKeyboardVisible = false;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  Editor(
                    controller: _controller,
                    justify: () {
                      _updateTextAlign(TextAlign.justify);
                    },
                    center: () {
                      _updateTextAlign(TextAlign.center);
                    },
                    left: () {
                      _updateTextAlign(TextAlign.left);
                    },
                    right: () {
                      _updateTextAlign(TextAlign.right);
                    },
                    bold: _toggleBold,
                    italic: _toggleItalic,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
