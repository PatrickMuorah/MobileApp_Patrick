import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String eventId;
  final String title;
  final String type; 
  final String location;
  final DateTime timeInfo;
  final String userId;

  EventModel({
    required this.eventId,
    required this.title,
    required this.type,
    required this.location,
    required this.timeInfo,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'title': title,
      'type': type,
      'location': location,
      'timeInfo': timeInfo.toIso8601String(),
      'userId': userId,
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      eventId: map['eventId'],
      title: map['title'],
      type: map['type'],
      location: map['location'],
      timeInfo: DateTime.parse(map['timeInfo']),
      userId: map['userId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'eventId': eventId,
      'title': title,
      'type': type,
      'location': location,
      'timeInfo': Timestamp.fromDate(timeInfo),
      'userId': userId,
    };
  }
}