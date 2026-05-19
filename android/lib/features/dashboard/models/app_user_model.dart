class AppUserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String roleLabel;
  final String? dojoId;
  final String? dojoName;
  final bool isActive;

  const AppUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.roleLabel,
    this.dojoId,
    this.dojoName,
    required this.isActive,
  });

  factory AppUserModel.fromJson(Map<String, dynamic> json) => AppUserModel(
    id: json['id'].toString(),
    name: json['name']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    role: json['role']?.toString() ?? '',
    roleLabel: json['role_label']?.toString() ?? json['role']?.toString() ?? '',
    dojoId: json['dojo_id']?.toString(),
    dojoName: json['dojo_name']?.toString(),
    isActive: json['is_active'] == true || json['is_active'] == 1,
  );
}

class CreatableRoleOption {
  final String value;
  final String label;

  const CreatableRoleOption({required this.value, required this.label});

  factory CreatableRoleOption.fromJson(Map<String, dynamic> json) =>
      CreatableRoleOption(
        value: json['value']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
      );
}
