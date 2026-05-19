import 'package:flutter/material.dart';
import '../models/pengurus_model.dart';
import '../repositories/pengurus_repository.dart';

class PengurusProvider extends ChangeNotifier {
  PengurusProvider._();
  static final PengurusProvider instance = PengurusProvider._();

  final PengurusRepository _repository = PengurusRepository();
  
  List<PengurusModel> _pengurus = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PengurusModel> get pengurus => _pengurus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPengurus() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pengurus = await _repository.getAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPengurus(PengurusModel pengurus) async {
    await _repository.create(pengurus);
    await fetchPengurus();
  }

  Future<void> updatePengurus(PengurusModel p) async {
    await _repository.update(p);
    await fetchPengurus();
  }

  Future<void> deletePengurus(String id) async {
    await _repository.delete(id);
    await fetchPengurus();
  }
}
