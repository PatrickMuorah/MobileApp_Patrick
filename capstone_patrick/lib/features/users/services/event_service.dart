import 'package:capstone_patrick/features/events/models/event_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Database> _getDB() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'reminders.db'),
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE events(eventId TEXT PRIMARY KEY, title TEXT, type TEXT, location TEXT, timeInfo TEXT, userId TEXT)',
        );
      },
    );
  }

  Future<void> saveEvent(EventModel event) async {
    final db = await _getDB();
    await db.insert('events', event.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    await _firestore.collection('events').doc(event.eventId).set(event.toFirestore());
  }

  Future<List<EventModel>> getEvents(String userId) async {
    final db = await _getDB();
    final List<Map<String, dynamic>> maps = await db.query(
      'events',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return List.generate(maps.length, (i) => EventModel.fromMap(maps[i]));
  }

  Future<void> deleteEvent(String eventId) async {
    final db = await _getDB();
    await db.delete('events', where: 'eventId = ?', whereArgs: [eventId]);
    await _firestore.collection('events').doc(eventId).delete();
  }
}