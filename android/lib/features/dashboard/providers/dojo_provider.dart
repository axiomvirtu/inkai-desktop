import 'package:flutter/material.dart';
import '../models/dojo_model.dart';
import '../repositories/dojo_repository.dart';

class DojoProvider extends ChangeNotifier {
  DojoProvider._();
  static final DojoProvider instance = DojoProvider._();

  final DojoRepository _repository = DojoRepository();
  
  List<DojoModel> _dojos = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<DojoModel> get dojos => _dojos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDojos() async {
    _isLoading = true;
    notifyListeners();
    try {
      _dojos = await _repository.getAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addDojo(DojoModel dojo) async {
    await _repository.create(dojo);
    await fetchDojos();
  }

  Future<void> updateDojo(DojoModel d) async {
    await _repository.update(d);
    await fetchDojos();
  }

  Future<void> deleteDojo(String id) async {
    await _repository.delete(id);
    await fetchDojos();
  }
}
