import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/auth_provider.dart';

class RegisterWizardScreen extends StatefulWidget {
  const RegisterWizardScreen({super.key});

  @override
  State<RegisterWizardScreen> createState() => _RegisterWizardScreenState();
}

class _RegisterWizardScreenState extends State<RegisterWizardScreen> {
  int _currentStep = 0;

  // Data pendaftaran sementara
  String? _primaryRole;
  final List<String> _secondaryRoles = [];
  int _childrenCount = 1;

  // Controllers — data diri
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dojoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  // Controllers — anak (maks 5)
  final List<TextEditingController> _childNameCtrl = List.generate(5, (_) => TextEditingController());
  final List<TextEditingController> _childDojoCtrl = List.generate(5, (_) => TextEditingController());
  final List<TextEditingController> _childBeltCtrl = List.generate(5, (_) => TextEditingController());

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dojoCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    for (final c in [..._childNameCtrl, ..._childDojoCtrl, ..._childBeltCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 5) {
      // Validasi langkah 4: kredensial
      if (_currentStep == 4) {
        _handleSubmit();
        return;
      }
      setState(() => _currentStep++);
    }
  }

  Future<void> _handleSubmit() async {
    if (_passCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata sandi tidak cocok!'), backgroundColor: Colors.red),
      );
      return;
    }
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan kata sandi (min. 6 karakter) wajib diisi.'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Map Indonesian Display Roles to DB Role Strings
    String mapRoleToDb(String displayRole) {
      switch (displayRole) {
        case 'Pengurus Kabupaten':
          return 'pengurus_kabupaten';
        case 'Pengurus Dojo':
          return 'pengurus_dojo';
        case 'Pelatih':
          return 'pelatih';
        case 'Orang Tua / Wali':
          return 'orang_tua';
        default:
          return 'orang_tua';
      }
    }

    final dbPrimaryRole = mapRoleToDb(_primaryRole ?? '');
    final dbSecondaryRoles = _secondaryRoles.map(mapRoleToDb).toList();

    final isOrangTua = _primaryRole == 'Orang Tua / Wali' || _secondaryRoles.contains('Orang Tua / Wali');
    final children = isOrangTua
        ? List.generate(_childrenCount, (i) => {
            'name': _childNameCtrl[i].text.trim(),
            'dojo': _childDojoCtrl[i].text.trim(),
            'belt': _childBeltCtrl[i].text.trim(),
          })
        : <Map<String, String>>[];

    final success = await AuthProvider.instance.register(
      email: _emailCtrl.text,
      password: _passCtrl.text,
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      primaryRole: dbPrimaryRole,
      secondaryRoles: dbSecondaryRoles,
      dojo: _dojoCtrl.text,
      children: children,
    );

    setState(() => _isSubmitting = false);

    if (!mounted) return;
    if (success) {
      setState(() => _currentStep = 5); // Tampilkan halaman sukses
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthProvider.instance.errorMessage ?? 'Pendaftaran gagal'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.textPrimary),
          onPressed: _prevStep,
        ),
        title: const Text('Pendaftaran Akun INKAI', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildStepperIndicator(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildCurrentStep(),
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperIndicator() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Row(
        children: List.generate(6, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomControls() {
    // Sembunyikan kontrol di step 5 (sukses)
    if (_currentStep == 5) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: _isSubmitting ? null : _prevStep,
              child: const Text('Kembali', style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            const SizedBox(),

          ElevatedButton(
            onPressed: _isSubmitting ? null : _nextStep,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(_currentStep == 4 ? 'Selesai & Kirim' : 'Selanjutnya'),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1Welcome();
      case 1:
        return _buildStep2PrimaryRole();
      case 2:
        return _buildStep3SecondaryRole();
      case 3:
        return _buildStep4Biodata();
      case 4:
        return _buildStep5Credentials();
      case 5:
        return _buildStep6Finish();
      default:
        return const SizedBox();
    }
  }

  // --- Layout Setiap Langkah ---

  Widget _buildStep1Welcome() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 40),
        Center(
          child: Image.asset('assets/images/Logo.png', height: 120),
        ),
        const SizedBox(height: 32),
        const Text(
          'Selamat Datang di INKAI', 
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          'Mari lengkapi profil Anda untuk bergabung dengan keluarga besar INKAI Kabupaten Pasuruan.', 
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary, height: 1.5),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStep2PrimaryRole() {
    return _wrapper(
      title: 'Pilih Peran Utama',
      subtitle: 'Pilih posisi utama Anda di INKAI.',
      child: Column(
        children: [
          _roleCard('Pengurus Kabupaten', LucideIcons.building),
          _roleCard('Pengurus Dojo', LucideIcons.home),
          _roleCard('Pelatih', LucideIcons.userCheck),
          _roleCard('Orang Tua / Wali', LucideIcons.users),
        ],
      ),
    );
  }

  Widget _buildStep3SecondaryRole() {
    // Tentukan opsi peran tambahan berdasarkan peran utama
    List<String> availableOptions = [];
    if (_primaryRole == 'Pengurus Kabupaten') {
      availableOptions = ['Pengurus Dojo', 'Pelatih', 'Orang Tua / Wali'];
    } else if (_primaryRole == 'Pengurus Dojo') {
      availableOptions = ['Pelatih', 'Orang Tua / Wali'];
    } else if (_primaryRole == 'Pelatih') {
      availableOptions = ['Orang Tua / Wali'];
    }

    final isOrangTuaSelected = _primaryRole == 'Orang Tua / Wali' || _secondaryRoles.contains('Orang Tua / Wali');

    return _wrapper(
      title: _primaryRole == 'Orang Tua / Wali' ? 'Data Atlet (Anak)' : 'Peran Tambahan (Opsional)',
      subtitle: _primaryRole == 'Orang Tua / Wali' 
          ? 'Berapa banyak anak yang ingin Anda daftarkan?' 
          : 'Apakah Anda juga merangkap jabatan lain?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_primaryRole != 'Orang Tua / Wali' && availableOptions.isEmpty)
            const Center(
              child: Text(
                'Tidak ada peran tambahan yang tersedia untuk posisi ini.',
                style: TextStyle(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
            
          if (_primaryRole != 'Orang Tua / Wali' && availableOptions.isNotEmpty)
            ...availableOptions.map((role) {
              final isSelected = _secondaryRoles.contains(role);
              return CheckboxListTile(
                value: isSelected,
                title: Text(role, style: const TextStyle(fontWeight: FontWeight.w500)),
                activeColor: AppColors.primary,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: isSelected ? AppColors.primary : const Color(0xFFE5E7EB)),
                ),
                tileColor: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.white,
                onChanged: (bool? checked) {
                  setState(() {
                    if (checked == true) {
                      _secondaryRoles.add(role);
                    } else {
                      _secondaryRoles.remove(role);
                    }
                  });
                },
              );
            }).map((widget) => Padding(padding: const EdgeInsets.only(bottom: 12), child: widget)),

          if (isOrangTuaSelected) ...[
            if (_primaryRole != 'Orang Tua / Wali') const SizedBox(height: 32),
            if (_primaryRole != 'Orang Tua / Wali')
              const Text(
                'Data Atlet (Anak)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            if (_primaryRole != 'Orang Tua / Wali') const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  const Text('Jumlah Atlet/Anak yang Didaftarkan:', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCountButton(
                        icon: LucideIcons.minus,
                        onTap: () {
                          if (_childrenCount > 1) setState(() => _childrenCount--);
                        },
                      ),
                      const SizedBox(width: 24),
                      Text(
                        '$_childrenCount',
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(width: 24),
                      _buildCountButton(
                        icon: LucideIcons.plus,
                        onTap: () {
                          if (_childrenCount < 5) setState(() => _childrenCount++);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCountButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
    );
  }

  Widget _buildStep4Biodata() {
    final isOrangTuaSelected = _primaryRole == 'Orang Tua / Wali' || _secondaryRoles.contains('Orang Tua / Wali');

    return _wrapper(
      title: 'Lengkapi Biodata',
      subtitle: 'Isi informasi dengan benar. Foto profil wajib menggunakan Karate Gi berlatar kuning.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_primaryRole != 'Orang Tua / Wali') ...[
            const Text('Data Diri Anda', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildTextField('Nama Lengkap', LucideIcons.user, controller: _nameCtrl),
            const SizedBox(height: 12),
            _buildTextField('Nomor WhatsApp', LucideIcons.phone, controller: _phoneCtrl),
            const SizedBox(height: 12),
            _buildTextField('Dojo / Ranting', LucideIcons.mapPin, controller: _dojoCtrl),
            const SizedBox(height: 16),
            _buildPhotoUpload('Unggah Pas Foto Anda'),
            const SizedBox(height: 32),
          ],

          if (isOrangTuaSelected)
            ...List.generate(_childrenCount, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Data Atlet (Anak ke-${index + 1})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    const SizedBox(height: 16),
                    _buildTextField('Nama Lengkap Anak', LucideIcons.user, controller: _childNameCtrl[index]),
                    const SizedBox(height: 12),
                    _buildTextField('Sabuk Saat Ini', LucideIcons.award, controller: _childBeltCtrl[index]),
                    const SizedBox(height: 12),
                    _buildTextField('Dojo Tempat Latihan', LucideIcons.mapPin, controller: _childDojoCtrl[index]),
                    const SizedBox(height: 16),
                    _buildPhotoUpload('Unggah Pas Foto Atlet (Opsional)'),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildStep5Credentials() {
    return _wrapper(
      title: 'Buat Kredensial Akun',
      subtitle: 'Gunakan email aktif dan kata sandi yang kuat untuk masuk ke aplikasi.',
      child: Column(
        children: [
          _buildTextField('Email', LucideIcons.mail, controller: _emailCtrl, textInputAction: TextInputAction.next),
          const SizedBox(height: 16),
          _buildPasswordField(
            hint: 'Kata Sandi',
            controller: _passCtrl,
            obscureText: _obscurePassword,
            onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          _buildPasswordField(
            hint: 'Konfirmasi Kata Sandi',
            controller: _confirmPassCtrl,
            obscureText: _obscureConfirmPassword,
            onToggle: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (_emailCtrl.text.isNotEmpty && _passCtrl.text.isNotEmpty && _confirmPassCtrl.text.isNotEmpty) {
                _nextStep();
              }
            },
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(LucideIcons.info, color: AppColors.primary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Setelah Anda menekan "Selesai & Kirim", akun akan dikirim ke Admin Pusat untuk ditinjau.',
                    style: TextStyle(color: AppColors.primary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(LucideIcons.lock, size: 20, color: AppColors.textSecondary),
        suffixIcon: IconButton(
          focusNode: FocusNode(skipTraversal: true),
          icon: Icon(
            obscureText ? LucideIcons.eyeOff : LucideIcons.eye,
            size: 20,
            color: AppColors.textSecondary,
          ),
          onPressed: onToggle,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildTextField(String hint, IconData icon, {bool obscure = false, TextEditingController? controller, TextInputAction? textInputAction}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildPhotoUpload(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () {}, // Nanti kita pasang ImagePicker
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB), style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFFF9FAFB),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.camera, color: AppColors.primary),
                ),
                const SizedBox(height: 12),
                const Text('Klik untuk memilih foto', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Format JPG/PNG (Otomatis Disesuaikan)', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep6Finish() {
    // Auto-navigate setelah 2 detik
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/pending-approval');
      }
    });

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 60),
        const Center(
          child: Icon(LucideIcons.checkCircle, size: 100, color: AppColors.success),
        ),
        const SizedBox(height: 40),
        const Text(
          'Pendaftaran Berhasil!',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        const Text(
          'Data Anda telah direkam. Akun Anda saat ini sedang ditinjau oleh Admin Pusat. Kami akan memberitahu Anda segera setelah disetujui.',
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pushReplacementNamed('/pending-approval'),
            icon: const Icon(LucideIcons.arrowRight, size: 18),
            label: const Text('Menuju Halaman Tunggu'),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
          ),
        ),
      ],
    );
  }

  // Helper untuk padding dan struktur umum per halaman
  Widget _wrapper({required String title, required String subtitle, required Widget child}) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Text(subtitle, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: 32),
        child,
      ],
    );
  }

  Widget _roleCard(String title, IconData icon) {
    final isSelected = _primaryRole == title;
    return GestureDetector(
      onTap: () => setState(() => _primaryRole = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.white,
          border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 16),
            Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: isSelected ? AppColors.primary : AppColors.textPrimary)),
            const Spacer(),
            if (isSelected) const Icon(LucideIcons.checkCircle2, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
