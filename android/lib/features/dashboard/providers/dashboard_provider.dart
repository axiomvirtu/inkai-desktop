import 'package:flutter/material.dart';
import '../repositories/athlete_repository.dart';
import '../repositories/dojo_repository.dart';
import '../repositories/pelatih_repository.dart';
import '../repositories/pengurus_repository.dart';
import '../repositories/championship_repository.dart';
import '../repositories/belt_exam_repository.dart';

class DashboardSummary {
  final int totalAthletes;
  final int totalDojo;
  final int totalPelatih;
  final int totalPengurus;
  final int activeEvents;
  final int upcomingExams;

  const DashboardSummary({
    this.totalAthletes = 0,
    this.totalDojo = 0,
    this.totalPelatih = 0,
    this.totalPengurus = 0,
    this.activeEvents = 0,
    this.upcomingExams = 0,
  });
}

class DashboardProvider extends ChangeNotifier {
  DashboardProvider._();
  static final DashboardProvider instance = DashboardProvider._();

  DashboardSummary _summary = const DashboardSummary();
  bool _isLoading = false;
  List<dynamic> _recentAthletes = [];
  List<dynamic> _recentExams = [];

  DashboardSummary get summary => _summary;
  bool get isLoading => _isLoading;
  List<dynamic> get recentAthletes => _recentAthletes;
  List<dynamic> get recentExams => _recentExams;

  Future<void> fetchDashboardData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        DojoRepository().getAll(),
        AthleteRepository().getAll(),
        PelatihRepository().getAll(),
        PengurusRepository().getAll(),
        ChampionshipRepository().fetchAll(),
        BeltExamRepository().fetchAll(),
      ]);
      final dojos = results[0] as List;
      final athletes = results[1] as List;
      final pelatih = results[2] as List;
      final pengurus = results[3] as List;
      final championships = results[4] as List;
      final beltExams = results[5] as List;

      _recentAthletes = athletes;
      _recentExams = beltExams;

      _summary = DashboardSummary(
        totalAthletes: athletes.length,
        totalDojo: dojos.length,
        totalPelatih: pelatih.length,
        totalPengurus: pengurus.length,
        activeEvents: championships.length,
        upcomingExams: beltExams.length,
      );
    } catch (e) {
      debugPrint('Error fetching dashboard summary: $e');
      _summary = const DashboardSummary();
      _recentAthletes = [];
      _recentExams = [];
    }

    _isLoading = false;
    notifyListeners();
  }
}
