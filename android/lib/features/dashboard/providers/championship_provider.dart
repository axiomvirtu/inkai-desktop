import 'package:flutter/material.dart';
import '../models/championship_model.dart';
import '../repositories/championship_repository.dart';

class ChampionshipProvider extends ChangeNotifier {
  ChampionshipProvider._();
  static final ChampionshipProvider instance = ChampionshipProvider._();

  final ChampionshipRepository _repo = ChampionshipRepository();
  List<ChampionshipEvent> _events = [];
  bool _isLoading = false;

  List<ChampionshipEvent> get events => _events;
  bool get isLoading => _isLoading;

  Future<void> fetchEvents() async {
    _isLoading = true;
    notifyListeners();
    _events = await _repo.fetchAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEvent(ChampionshipEvent event) async {
    await _repo.createEvent(event);
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> updateEvent(ChampionshipEvent updated) async {
    await _repo.updateEvent(updated);
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> deleteEvent(String id) async {
    await _repo.deleteEvent(id);
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> addRegistration(String eventId, ChampionshipRegistration registration) async {
    await _repo.addRegistration(eventId, registration);
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> updateRegistration(String eventId, ChampionshipRegistration updatedRegistration) async {
    await _repo.updateRegistration(eventId, updatedRegistration);
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> deleteRegistration(String eventId, String registrationId) async {
    await _repo.deleteRegistration(eventId, registrationId);
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> addResult(String eventId, ChampionshipResult result) async {
    await _repo.addResult(eventId, result);
    _events = _repo.cached;
    notifyListeners();
  }

  Future<void> deleteResult(String eventId, String resultId) async {
    await _repo.deleteResult(eventId, resultId);
    _events = _repo.cached;
    notifyListeners();
  }
}
