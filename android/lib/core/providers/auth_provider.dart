import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../auth/app_session.dart';
import '../auth/token_storage.dart';
import '../config/api_config.dart';
import '../config/role_features.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider._();
  static final AuthProvider instance = AuthProvider._();

  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AppRole get role => AppSession.role;

  Future<void> tryRestoreSession() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) return;

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.authMe),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode != 200) {
        await TokenStorage.clear();
        return;
      }
      final data = json.decode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) return;
      final user = data['user'] as Map<String, dynamic>;
      AppSession.setFromApiUser(user, token);
      _isAuthenticated = true;
      notifyListeners();
    } catch (_) {
      await TokenStorage.clear();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.authLogin),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email.trim(),
          'password': password,
        }),
      );

      final data = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 || data['success'] != true) {
        _errorMessage = data['message']?.toString() ?? 'Login gagal';
        return false;
      }

      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;
      AppSession.setFromApiUser(user, token);
      await TokenStorage.saveSession(token, json.encode(user));

      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Tidak dapat terhubung ke server. Periksa internet Anda.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String primaryRole,
    required List<String> secondaryRoles,
    required String dojo,
    String avatarUrl = '',
    List<Map<String, String>> children = const [],
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.authRegister),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email.trim().toLowerCase(),
          'password': password,
          'name': name.trim(),
          'phone': phone.trim(),
          'primary_role': primaryRole,
          'secondary_roles': secondaryRoles,
          'dojo': dojo.trim(),
          'avatar_url': avatarUrl,
          'children': children,
        }),
      );

      final data = json.decode(response.body) as Map<String, dynamic>;
      if ((response.statusCode != 200 && response.statusCode != 201) || data['success'] != true) {
        _errorMessage = data['message']?.toString() ?? 'Pendaftaran gagal';
        return false;
      }

      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;
      AppSession.setFromApiUser(user, token);
      await TokenStorage.saveSession(token, json.encode(user));

      // Tandai sebagai "pending" — BUKAN authenticated penuh
      _isAuthenticated = false; // biarkan false agar tidak masuk Dashboard
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Tidak dapat terhubung ke server. Periksa internet Anda.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> checkRegistrationStatus() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.registrationStatus),
        headers: {'Authorization': 'Bearer $token'},
      );

      final data = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && data['success'] == true) {
        final isActive = data['is_active'] == true;
        if (isActive) {
          // Jika sudah disetujui, coba restore session secara resmi (memanggil /api/auth/me)
          await tryRestoreSession();
          return true;
        }
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final token = AppSession.authToken;
    if (token != null) {
      try {
        await http.post(
          Uri.parse(ApiConfig.authLogout),
          headers: {'Authorization': 'Bearer $token'},
        );
      } catch (_) {}
    }
    await TokenStorage.clear();
    AppSession.clear();
    _isAuthenticated = false;
    notifyListeners();
  }
}
