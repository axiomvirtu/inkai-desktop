import 'package:flutter/material.dart';
import '../models/schedule_event.dart';
import '../repositories/schedule_repository.dart';

class ScheduleProvider extends ChangeNotifier {
  ScheduleProvider._();
  static final ScheduleProvider instance = ScheduleProvider._();

  final ScheduleRepository _repo = ScheduleRepository();
  List<ScheduleEvent> _events = [];
  bool _isLoading = false;

  List<ScheduleEvent> get events => List.unmodifiable(_events);
  bool get isLoading => _isLoading;

  Future<void> fetchEvents() async {
    _isLoading = true;
    notifyListeners();
    _events = await _repo.fetchAll();
    _isLoading = false;
    notifyListeners();
  }

  List<ScheduleEvent> forDay(DateTime day, {ScheduleEventType? type}) {
    return _events.where((e) {
      if (type != null && e.type != type) return false;
      return e.occursOn(day);
    }).toList();
  }

  List<ScheduleEvent> filtered({ScheduleEventType? type}) {
    if (type == null) return List.unmodifiable(_events);
    return _events.where((e) => e.type == type).toList();
  }

  bool hasEventOnDay(DateTime day, {ScheduleEventType? type}) {
    return _events.any((e) {
      if (type != null && e.type != type) return false;
      return e.occursOn(day);
    });
  }

  ScheduleEvent? get nextUpcoming {
    final now = DateTime.now();
    final upcoming = _events
        .where((e) => e.startDateTime.isAfter(now))
        .toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  Future<void> addEvent(ScheduleEvent event) async {
    await _repo.add(event);
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> updateEvent(ScheduleEvent updated) async {
    if (updated.id != null) {
      await _repo.update(updated, updated.id!);
    }
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> deleteEvent(ScheduleEvent event) async {
    if (event.id != null) {
      await _repo.delete(event.id!);
    } else {
      _events.removeWhere(
        (e) => e.startDateTime == event.startDateTime && e.title == event.title,
      );
    }
    _events = _repo.cached;
    notifyListeners();
  }
}
