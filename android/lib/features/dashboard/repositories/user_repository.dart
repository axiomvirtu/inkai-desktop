import '../../../core/api/api_client.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';
import '../../../core/config/api_config.dart';
import '../models/app_user_model.dart';

class UserRepository {
  Future<List<AppUserModel>> fetchUsers() async {
    final rows = await ApiClient.getList(ApiConfig.users, auth: true);
    return rows.map(AppUserModel.fromJson).toList();
  }

  Future<List<CreatableRoleOption>> fetchCreatableRoles() async {
    final rows = await ApiClient.getList(ApiConfig.usersCreatableRoles, auth: true);
    return rows.map(CreatableRoleOption.fromJson).toList();
  }

  Future<({String? id, String? tempPassword, String? error})> createUser({
    required String name,
    required String email,
    required String role,
    String? password,
    String? dojoId,
    String? dojoName,
    bool autoGeneratePassword = true,
    bool isActive = true,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'role': role,
      'is_active': isActive,
      'auto_generate_password': autoGeneratePassword,
    };
    if (email.isNotEmpty) body['email'] = email;
    if (password != null && password.isNotEmpty) {
      body['password'] = password;
      body['auto_generate_password'] = false;
    }
    if (dojoId != null && dojoId.isNotEmpty) body['dojo_id'] = dojoId;
    if (dojoName != null && dojoName.isNotEmpty) body['dojo_name'] = dojoName;

  // Pengurus dojo: server paksa dojo_id dari session
    if (AppSession.currentRole == AppRole.pengurusDojo) {
      body['dojo_id'] = AppSession.dojoId;
      body['dojo_name'] = AppSession.dojoName;
    }

    final res = await ApiClient.post(ApiConfig.users, body, auth: true);
    if (res == null || res['success'] != true) {
      return (id: null, tempPassword: null, error: res?['message']?.toString() ?? 'Gagal membuat user');
    }
    return (
      id: res['id']?.toString(),
      tempPassword: res['temporary_password']?.toString(),
      error: null,
    );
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
    final body = <String, dynamic>{
      'name': name,
      'role': role,
      'is_active': isActive,
      'dojo_id': dojoId,
      'dojo_name': dojoName,
    };
    if (password != null && password.isNotEmpty) body['password'] = password;

    final res = await ApiClient.put('${ApiConfig.users}/$id', body, auth: true);
    if (res == null || res['success'] != true) {
      return res?['message']?.toString() ?? 'Gagal memperbarui';
    }
    return null;
  }

  Future<String?> deleteUser(String id) async {
    final ok = await ApiClient.delete('${ApiConfig.users}/$id', auth: true);
    return ok ? null : 'Gagal menghapus user';
  }
}
