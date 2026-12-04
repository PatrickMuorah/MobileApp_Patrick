import 'package:capstone_patrick/features/events/models/event_model.dart';
import 'package:flutter/material.dart';
import '../services/event_service.dart';

class EventProvider extends ChangeNotifier {
  final EventService _service = EventService();
  List<EventModel> _events = [];
  bool _isLoading = false;
  List<EventModel> get events => _events;
  bool get isLoading => _isLoading;

  Future<void> loadEvents(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _events = await _service.getEvents(userId);
    } catch (e) {
      print("Error loading events: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addEvent(EventModel event) async {
    await _service.saveEvent(event);
    await loadEvents(event.userId);
  }

  Future<void> removeEvent(String eventId, String userId) async {
    await _service.deleteEvent(eventId);
    await loadEvents(userId);
  }
}