import 'package:capstone_patrick/features/events/models/event_model.dart';
import '../services/event_service.dart';

class EventRepository {
  final EventService _eventService;

  EventRepository(this._eventService);

  Future<void> addEvent(EventModel event) {
    return _eventService.saveEvent(event);
  }

  Future<List<EventModel>> getEvents(String userId) {
    return _eventService.getEvents(userId);
  }

  Future<void> deleteEvent(String eventId) {
    return _eventService.deleteEvent(eventId);
  }
}