class Note {
  int? id;
  String title;
  String content;
  String date;
  String? mood;
  String? imagePath;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.date,
    this.mood,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date,
      'mood': mood,
      'image_path': imagePath,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      date: map['date'],
      mood: map['mood'],
      imagePath: map['image_path'],
    );
  }
}
