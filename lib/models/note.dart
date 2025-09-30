class Note {
  final String title;
  final String content;
  final String? pdfPath;
  final DateTime createdAt;

  Note({
    required this.title,
    required this.content,
    this.pdfPath,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'pdfPath': pdfPath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      title: json['title'],
      content: json['content'],
      pdfPath: json['pdfPath'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
