import 'dart:convert';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:markdown/markdown.dart' as md;
import 'package:quill_delta/quill_delta.dart'; // Explicitly import Delta

quill.Document markdownToQuill(String markdown) {
  final document = quill.Document();
  final lines = markdown.split('\n');

  for (var line in lines) {
    if (line.trim().isEmpty) {
      document.insert(document.length, '\n');
      continue;
    }

    // Handle headings
    if (line.startsWith('# ')) {
      document.insert(document.length, Delta()..insert(line.substring(2) + '\n', quill.Attribute.h1.toJson()));
      continue;
    } else if (line.startsWith('## ')) {
      document.insert(document.length, Delta()..insert(line.substring(3) + '\n', quill.Attribute.h2.toJson()));
      continue;
    } else if (line.startsWith('### ')) {
      document.insert(document.length, Delta()..insert(line.substring(4) + '\n', quill.Attribute.h3.toJson()));
      continue;
    }

    // Handle bullet points
    if (line.startsWith('- ') || line.startsWith('* ')) {
      document.insert(document.length, Delta()..insert(line.substring(2) + '\n', quill.Attribute.fromKeyValue('list', 'bullet')?.toJson()));
      continue;
    }

    // Handle numbered lists (simple case)
    if (RegExp(r'^\d+\. ').hasMatch(line)) {
      document.insert(document.length, Delta()..insert(line.substring(line.indexOf('.') + 2) + '\n', quill.Attribute.fromKeyValue('list', 'ordered')?.toJson()));
      continue;
    }

    // Handle code blocks (simple fenced code block detection)
    if (line.trim().startsWith('```')) {
      // This is a simplified approach. A full markdown parser would handle multi-line code blocks.
      // For now, we'll just insert the line as plain text and rely on Quill's code block attribute.
      // The AI is instructed to use fenced code blocks, so we'll look for the closing ```
      final codeBlockContent = StringBuffer();
      bool inCodeBlock = true;
      while (lines.indexOf(line) + 1 < lines.length && inCodeBlock) {
        line = lines[lines.indexOf(line) + 1];
        if (line.trim().startsWith('```')) {
          inCodeBlock = false;
        } else {
          codeBlockContent.writeln(line);
        }
      }
      if (codeBlockContent.isNotEmpty) {
        document.insert(document.length, Delta()..insert(codeBlockContent.toString(), quill.Attribute.codeBlock.toJson()));
        document.insert(document.length, '\n'); // Newline after code block
      }
      continue;
    }

    // Basic text with bold/italic (simplified)
    // This is a very basic attempt and won't handle nested formatting or complex cases.
    // A full markdown parser would be needed for robust conversion.
    final boldRegex = RegExp(r'\*\*(.*?)\*\*');
    final italicRegex = RegExp(r'_(.*?)_'); // Gemini prompt says "ABSOLUTELY NEVER use asterisks (*) for bold or italic formatting." so using underscore for italic.

    List<TextSegment> segments = [];
    int lastIndex = 0;

    // Process bold
    line.replaceAllMapped(boldRegex, (match) {
      if (match.start > lastIndex) {
        segments.add(TextSegment(line.substring(lastIndex, match.start), {}));
      }
      segments.add(TextSegment(match.group(1)!, {'bold': true}));
      lastIndex = match.end;
      return ''; // Replace with empty string to avoid re-matching
    });

    // Process italic on remaining parts
    if (lastIndex < line.length) {
      String remaining = line.substring(lastIndex);
      remaining.replaceAllMapped(italicRegex, (match) {
        if (match.start > 0) {
          segments.add(TextSegment(remaining.substring(0, match.start), {}));
        }
        segments.add(TextSegment(match.group(1)!, {'italic': true}));
        return '';
      });
      if (remaining.isNotEmpty) {
        segments.add(TextSegment(remaining, {}));
      }
    } else if (segments.isEmpty) {
      segments.add(TextSegment(line, {}));
    }


    for (var segment in segments) {
      document.insert(document.length, Delta()..insert(segment.text, segment.attributes));
    }
    document.insert(document.length, '\n');
  }

  return document;
}

class TextSegment {
  final String text;
  final Map<String, dynamic> attributes;

  TextSegment(this.text, this.attributes);
}
