class Notes {
  final int? id;
  final String title;
  final String description;
  final DateTime timeStamp;

  Notes({
    this.id,
    required this.title,
    required this.description,
    required this.timeStamp,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'timeStamp': timeStamp.toIso8601String(),
    };
  }

  factory Notes.fromMap(Map<String, dynamic> map) {
    return Notes(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      timeStamp: DateTime.parse(map['timeStamp']),
    );
  }

  Notes copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? timeStamp,
  }) {
    return Notes(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      timeStamp: timeStamp ?? this.timeStamp,
    );
  }
}
