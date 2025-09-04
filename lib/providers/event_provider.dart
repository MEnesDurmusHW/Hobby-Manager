import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../repositories/event_repository.dart';

class EventProvider extends ChangeNotifier {
  final EventRepository _eventRepository = EventRepository();
  
  List<Event> _events = [];
  List<Event> _upcomingEvents = [];
  bool _isLoading = false;

  List<Event> get events => _events;
  List<Event> get upcomingEvents => _upcomingEvents;
  bool get isLoading => _isLoading;

  Future<void> loadEvents() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _events = await _eventRepository.getAll();
      _upcomingEvents = await _eventRepository.getUpcomingEvents(5);
    } catch (e) {
      debugPrint('Error loading events: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEvent(Event event) async {
    try {
      final id = await _eventRepository.insert(event);
      final newEvent = event.copyWith(id: id);
      _events.add(newEvent);
      _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      
      // Upcoming events'i yeniden yükle
      _upcomingEvents = await _eventRepository.getUpcomingEvents(5);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding event: $e');
      rethrow;
    }
  }

  Future<void> updateEvent(Event event) async {
    try {
      await _eventRepository.update(event);
      final index = _events.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        _events[index] = event;
        _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
        
        // Upcoming events'i yeniden yükle
        _upcomingEvents = await _eventRepository.getUpcomingEvents(5);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating event: $e');
      rethrow;
    }
  }

  Future<void> deleteEvent(int id) async {
    try {
      await _eventRepository.delete(id);
      _events.removeWhere((event) => event.id == id);
      _upcomingEvents.removeWhere((event) => event.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting event: $e');
      rethrow;
    }
  }

  Future<List<Event>> getEventsForDay(DateTime date) async {
    return await _eventRepository.getEventsForDay(date);
  }

  Future<List<Event>> getEventsForWeek(DateTime startOfWeek) async {
    return await _eventRepository.getEventsForWeek(startOfWeek);
  }

  Future<List<Event>> getEventsByDateRange(DateTime startDate, DateTime endDate) async {
    return await _eventRepository.getEventsByDateRange(startDate, endDate);
  }

  Event? getEventById(int id) {
    try {
      return _events.firstWhere((event) => event.id == id);
    } catch (e) {
      return null;
    }
  }
}
