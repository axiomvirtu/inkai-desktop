import 'package:flutter/material.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';
import '../models/app_user_model.dart';
import '../repositories/user_repository.dart';

class UserProvider extends ChangeNotifier {
  UserProvider._();
  static final UserProvider instance = UserProvider._();

  final UserRepository _repo = UserRepository();
  List<AppUserModel> _users = [];
  List<CreatableRoleOption> _creatableRoles = [];
  bool _isLoading = false;
  String? _error;

  List<AppUserModel> get users => List.unmodifiable(_users);
  List<CreatableRoleOption> get creatableRoles => List.unmodifiable(_creatableRoles);
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get canManage => AppSession.role.canManageUsers;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _creatableRoles = await _repo.fetchCreatableRoles();
      _users = await _repo.fetchUsers();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<({String? error, String? tempPassword})> createUser({
    required String name,
    required String email,
    required String role,
    String? password,
    String? dojoId,
    String? dojoName,
    bool autoPassword = true,
  }) async {
    final result = await _repo.createUser(
      name: name,
      email: email,
      role: role,
      password: password,
      dojoId: dojoId,
      dojoName: dojoName,
      autoGeneratePassword: autoPassword,
    );
    if (result.error != null) return (error: result.error, tempPassword: null);
    await load();
    return (error: null, tempPassword: result.tempPassword);
  }

  Future<String?> updateUser({
    required String id,
    required String name,
    required String role,
    String? password,
    String? dojoId,
    String? dojoName,
    required bool isActive,
  }) async {
    final err = await _repo.updateUser(
      id: id,
      name: name,
      role: role,
      password: password,
      dojoId: dojoId,
      dojoName: dojoName,
      isActive: isActive,
    );
    if (err == null) await load();
    return err;
  }

  Future<String?> deleteUser(String id) async {
    final err = await _repo.deleteUser(id);
    if (err == null) await load();
    return err;
  }
}
