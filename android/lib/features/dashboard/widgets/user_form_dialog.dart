import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';
import '../../../core/theme/app_colors.dart';
import '../models/app_user_model.dart';
import '../providers/dojo_provider.dart';
import '../providers/user_provider.dart';

class UserFormDialog extends StatefulWidget {
  final AppUserModel? user;
  final List<CreatableRoleOption> roleOptions;

  const UserFormDialog({super.key, this.user, required this.roleOptions});

  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passCtrl;
  late TextEditingController _dojoIdCtrl;
  late TextEditingController _dojoNameCtrl;
  List<String> _selectedRoles = [];
  bool _isActive = true;
  bool _autoPassword = true;
  bool _saving = false;

  bool get _isEdit => widget.user != null;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _nameCtrl = TextEditingController(text: u?.name ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _passCtrl = TextEditingController();
    _dojoIdCtrl = TextEditingController(text: u?.dojoId ?? AppSession.dojoId ?? '');
    _dojoNameCtrl = TextEditingController(text: u?.dojoName ?? AppSession.dojoName ?? '');
    if (u != null && u.role.isNotEmpty) {
      _selectedRoles = u.role.split(',').map((e) => e.trim()).toList();
    } else {
      _selectedRoles = [widget.roleOptions.firstOrNull?.value ?? 'pelatih'];
    }
    _isActive = u?.isActive ?? true;
    if (AppSession.role == AppRole.pengurusDojo) {
      if (!_selectedRoles.contains('orang_tua')) {
        _selectedRoles = ['pelatih'];
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _dojoIdCtrl.dispose();
    _dojoNameCtrl.dispose();
    super.dispose();
  }

  bool get _needsDojo =>
      _selectedRoles.contains('pelatih') ||
      _selectedRoles.contains('orang_tua') ||
      _selectedRoles.contains('pengurus_dojo');

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    String? tempPass;
    String? err;

    if (_isEdit) {
      err = await UserProvider.instance.updateUser(
        id: widget.user!.id,
        name: _nameCtrl.text.trim(),
        role: _selectedRoles.join(','),
        password: _passCtrl.text.isEmpty ? null : _passCtrl.text,
        dojoId: _needsDojo ? _dojoIdCtrl.text.trim() : null,
        dojoName: _needsDojo ? _dojoNameCtrl.text.trim() : null,
        isActive: _isActive,
      );
    } else {
      final created = await UserProvider.instance.createUser(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        role: _selectedRoles.join(','),
        password: _autoPassword ? null : _passCtrl.text,
        dojoId: _needsDojo ? _dojoIdCtrl.text.trim() : null,
        dojoName: _needsDojo ? _dojoNameCtrl.text.trim() : null,
        autoPassword: _autoPassword,
      );
      err = created.error;
      tempPass = created.tempPassword;
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red),
      );
      return;
    }

    Navigator.pop(context);
    if (tempPass != null && tempPass.isNotEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Akun berhasil dibuat'),
          content: SelectableText(
            'Email: ${_emailCtrl.text.trim()}\nPassword sementara: $tempPass\n\nSampaikan ke user dan minta ganti setelah login pertama.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 520,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isEdit ? 'Edit Akun Login' : 'Tambah Akun Login',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(LucideIcons.x, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tidak ada pendaftaran mandiri. Akun dibuat oleh admin/pengurus.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const Divider(height: 24),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama lengkap *'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email login *'),
                    enabled: !_isEdit,
                    validator: (v) =>
                        v == null || !v.contains('@') ? 'Email valid wajib' : null,
                  ),
                  const SizedBox(height: 12),
                  const Text('Pilih Hak Akses (Bisa lebih dari satu) *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: widget.roleOptions.map((r) {
                        return CheckboxListTile(
                          dense: true,
                          title: Text(r.label, style: const TextStyle(fontSize: 13)),
                          value: _selectedRoles.contains(r.value),
                          onChanged: (bool? checked) {
                            setState(() {
                              if (checked == true) {
                                if (!_selectedRoles.contains(r.value)) _selectedRoles.add(r.value);
                              } else {
                                _selectedRoles.remove(r.value);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  if (_needsDojo) ...[
                    const SizedBox(height: 12),
                    if (AppSession.role == AppRole.admin ||
                        AppSession.role == AppRole.pengurusKabupaten)
                      DropdownButtonFormField<String>(
                        value: _dojoIdCtrl.text.isEmpty ? null : _dojoIdCtrl.text,
                        decoration: const InputDecoration(labelText: 'Dojo'),
                        items: [
                          const DropdownMenuItem(value: '', child: Text('— Pilih dojo —')),
                          ...DojoProvider.instance.dojos.map(
                            (d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(d.name),
                            ),
                          ),
                        ],
                        onChanged: (id) {
                          if (id == null) return;
                          final d = DojoProvider.instance.dojos
                              .where((x) => x.id == id)
                              .firstOrNull;
                          setState(() {
                            _dojoIdCtrl.text = id;
                            _dojoNameCtrl.text = d?.name ?? '';
                          });
                        },
                      )
                    else
                      TextFormField(
                        enabled: false,
                        controller: _dojoNameCtrl,
                        decoration: const InputDecoration(labelText: 'Dojo'),
                      ),
                  ],
                  if (!_isEdit) ...[
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Buat password otomatis'),
                      subtitle: const Text('Password acak ditampilkan sekali setelah simpan'),
                      value: _autoPassword,
                      onChanged: (v) => setState(() => _autoPassword = v),
                    ),
                  ],
                  if (!_autoPassword || _isEdit) ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: _isEdit ? 'Password baru (opsional)' : 'Password *',
                      ),
                      validator: (v) {
                        if (_isEdit && (v == null || v.isEmpty)) return null;
                        if (!_autoPassword && (v == null || v.length < 8)) {
                          return 'Min. 8 karakter';
                        }
                        return null;
                      },
                    ),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Akun aktif'),
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_isEdit ? 'Simpan' : 'Buat Akun'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
