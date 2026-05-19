import 'package:flutter/material.dart';
import '../models/pelatih_model.dart';
import '../repositories/pelatih_repository.dart';

class PelatihProvider extends ChangeNotifier {
  PelatihProvider._();
  static final PelatihProvider instance = PelatihProvider._();

  final PelatihRepository _repository = PelatihRepository();
  
  List<PelatihModel> _pelatih = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PelatihModel> get pelatih => _pelatih;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPelatih() async {
    _isLoading = true;
    notifyListeners();
    _pelatih = await _repository.getAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPelatih(PelatihModel p) async {
    await _repository.create(p);
    await fetchPelatih();
  }

  Future<void> updatePelatih(PelatihModel p) async {
    await _repository.update(p);
    await fetchPelatih();
  }

  Future<void> deletePelatih(String id) async {
    await _repository.delete(id);
    await fetchPelatih();
  }
}
