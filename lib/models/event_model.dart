import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final String venue;
  final String category;
  final DateTime dateTime;
  final int capacity;
  final int registeredCount;
  final String organizerId;
  final String? imageUrl;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.venue,
    required this.category,
    required this.dateTime,
    required this.capacity,
    this.registeredCount = 0,
    required this.organizerId,
    this.imageUrl,
  });

  bool get isFull => registeredCount >= capacity;

  factory EventModel.fromMap(Map<String, dynamic> map, String id) {
    return EventModel(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      venue: map['venue'] as String? ?? '',
      category: map['category'] as String? ?? '',
      dateTime: (map['dateTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      capacity: (map['capacity'] as num?)?.toInt() ?? 0,
      registeredCount: (map['registeredCount'] as num?)?.toInt() ?? 0,
      organizerId: map['organizerId'] as String? ?? '',
      imageUrl: map['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'venue': venue,
        'category': category,
        'dateTime': Timestamp.fromDate(dateTime),
        'capacity': capacity,
        'registeredCount': registeredCount,
        'organizerId': organizerId,
        'imageUrl': imageUrl,
      };
}
