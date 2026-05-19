import 'package:flutter/material.dart';
import '../models/belt_exam_model.dart';
import '../repositories/belt_exam_repository.dart';

class BeltExamProvider extends ChangeNotifier {
  BeltExamProvider._();
  static final BeltExamProvider instance = BeltExamProvider._();

  final BeltExamRepository _repo = BeltExamRepository();
  List<BeltExamSession> _sessions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<BeltExamSession> get sessions => _sessions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchSessions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _sessions = await _repo.fetchAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSession(BeltExamSession session) async {
    await _repo.createSession(session);
    _sessions = _repo.cached;
    notifyListeners();
  }

  Future<void> updateSession(BeltExamSession updated) async {
    await _repo.updateSession(updated);
    _sessions = _repo.cached;
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    await _repo.deleteSession(id);
    _sessions = _repo.cached;
    notifyListeners();
  }

  Future<void> addParticipant(String sessionId, BeltExamParticipant participant) async {
    await _repo.addParticipant(sessionId, participant);
    _sessions = _repo.cached;
    notifyListeners();
  }

  Future<void> updateParticipant(String sessionId, BeltExamParticipant updatedParticipant) async {
    await _repo.updateParticipant(sessionId, updatedParticipant);
    _sessions = _repo.cached;
    notifyListeners();
  }

  Future<void> deleteParticipant(String sessionId, String athleteId) async {
    final session = _sessions.where((s) => s.id == sessionId).firstOrNull;
    if (session == null) return;
    final part = session.participants.where((p) => p.athleteId == athleteId).firstOrNull;
    if (part == null || part.recordId.isEmpty) return;
    await _repo.deleteParticipant(sessionId, part.recordId);
    _sessions = _repo.cached;
    notifyListeners();
  }
}
