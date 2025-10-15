class EventModel {
  final String id;
  final String title;
  final String description;
  final String date;
  final String imageBase64;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.imageBase64,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': date,
      'imageBase64': imageBase64,
    };
  }

  factory EventModel.fromMap(String id, Map<String, dynamic> map) {
    return EventModel(
      id: id,
      title: map['title'],
      description: map['description'],
      date: map['date'],
      imageBase64: map['imageBase64'],
    );
  }
}
