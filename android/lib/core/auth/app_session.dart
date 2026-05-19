import '../config/role_features.dart';

class AppSession {
  AppSession._();

  static AppRole? currentRole;
  static String? currentDojoId;
  static String? currentDojoName;
  static String? authToken;
  static String? currentUserId;
  static String? currentUserEmail;
  static String? currentUserName;

  static void setRole(AppRole role) => currentRole = role;

  static void setDojoContext({required String id, required String name}) {
    currentDojoId = id;
    currentDojoName = name;
  }

  static void clearDojoContext() {
    currentDojoId = null;
    currentDojoName = null;
  }

  static void clear() {
    currentRole = null;
    authToken = null;
    currentUserId = null;
    currentUserEmail = null;
    currentUserName = null;
    clearDojoContext();
  }

  static String? get dojoId => currentDojoId;
  static String? get dojoName => currentDojoName;

  static AppRole get role => currentRole ?? AppRole.admin;

  static AppRole roleFromApi(String roleStr) {
    if (roleStr.isEmpty) return AppRole.admin;
    
    final roles = roleStr.split(',').map((e) {
      final clean = e.trim().toLowerCase();
      if (clean == 'pengurus kabupaten' || clean == 'pengurus_kabupaten') return 'pengurus_kabupaten';
      if (clean == 'pengurus dojo' || clean == 'pengurus_dojo' || clean == 'pengurus') return 'pengurus_dojo';
      if (clean == 'pelatih') return 'pelatih';
      if (clean == 'orang tua' || clean == 'orang_tua' || clean == 'orang tua / wali') return 'orang_tua';
      if (clean == 'admin') return 'admin';
      return clean;
    }).toList();
    
    // Pick the highest privilege role
    if (roles.contains('admin')) return AppRole.admin;
    if (roles.contains('pengurus_kabupaten')) return AppRole.pengurusKabupaten;
    if (roles.contains('pengurus_dojo')) return AppRole.pengurusDojo;
    if (roles.contains('pelatih')) return AppRole.pelatih;
    if (roles.contains('orang_tua')) return AppRole.orangTua;
    
    return AppRole.admin;
  }

  static AppRole fromLoginLabel(String label) {
    switch (label) {
      case 'Admin':
        return AppRole.admin;
      case 'Pengurus Kabupaten':
        return AppRole.pengurusKabupaten;
      case 'Pengurus Dojo':
      case 'Pengurus':
        return AppRole.pengurusDojo;
      case 'Pelatih':
        return AppRole.pelatih;
      case 'Orang Tua':
        return AppRole.orangTua;
      default:
        return AppRole.admin;
    }
  }

  static void setFromApiUser(Map<String, dynamic> user, String token) {
    authToken = token;
    currentUserId = user['id']?.toString();
    currentUserEmail = user['email']?.toString();
    currentUserName = user['name']?.toString();
    currentRole = roleFromApi(user['role']?.toString() ?? 'admin');

    final dojoId = user['dojo_id']?.toString();
    final dojoName = user['dojo_name']?.toString();
    if (currentRole == AppRole.pengurusDojo &&
        dojoId != null &&
        dojoId.isNotEmpty) {
      setDojoContext(id: dojoId, name: dojoName ?? 'Dojo');
    } else if (currentRole == AppRole.pengurusKabupaten) {
      clearDojoContext();
    }
  }

  static String roleLabel(AppRole role) => role.label;
}
