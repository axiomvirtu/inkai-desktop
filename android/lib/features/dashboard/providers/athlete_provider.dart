import 'package:flutter/material.dart';
import '../models/athlete_model.dart';
import '../repositories/athlete_repository.dart';

class AthleteProvider extends ChangeNotifier {
  AthleteProvider._();
  static final AthleteProvider instance = AthleteProvider._();

  final AthleteRepository _repository = AthleteRepository();
  
  List<AthleteModel> _athletes = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AthleteModel> get athletes => _athletes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAthletes() async {
    _isLoading = true;
    notifyListeners();

    _athletes = await _repository.getAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addAthlete(AthleteModel athlete) async {
    await _repository.create(athlete);
    await fetchAthletes();
  }

  Future<void> updateAthlete(AthleteModel athlete) async {
    await _repository.update(athlete);
    await fetchAthletes();
  }

  Future<void> deleteAthlete(String id) async {
    await _repository.delete(id);
    await fetchAthletes();
  }
}
