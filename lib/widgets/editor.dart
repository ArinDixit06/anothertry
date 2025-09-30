import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';

class Editor extends StatefulWidget {
  final VoidCallback justify;
  final VoidCallback center;
  final VoidCallback left;
  final VoidCallback right;
  final VoidCallback? bold;
  final VoidCallback? italic;
  final TextEditingController controller;

  const Editor({
    super.key,
    required this.justify,
    required this.center,
    required this.left,
    required this.right,
    this.bold,
    this.italic,
    required this.controller,
  });

  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            onPressed: widget.justify,
            icon: const Icon(Icons.format_align_justify),
          ),
          IconButton(
            onPressed: widget.center,
            icon: const Icon(Icons.format_align_center),
          ),
          IconButton(
            onPressed: widget.left,
            icon: const Icon(Icons.format_align_left),
          ),
          IconButton(
            onPressed: widget.right,
            icon: const Icon(Icons.format_align_right),
          ),
          IconButton(
            onPressed: widget.bold,
            icon: const Icon(Icons.format_bold),
          ),
          IconButton(
            onPressed: widget.italic,
            icon: const Icon(Icons.format_italic),
          ),
        ],
      ),
    );
  }
}
