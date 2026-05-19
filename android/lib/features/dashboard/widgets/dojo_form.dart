import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/dojo_model.dart';

class DojoForm extends StatefulWidget {
  final DojoModel? dojo;
  final Function(DojoModel) onSave;

  const DojoForm({super.key, this.dojo, required this.onSave});

  @override
  State<DojoForm> createState() => _DojoFormState();
}

class _DojoFormState extends State<DojoForm> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _idController;
  late TextEditingController _kotaController;
  late TextEditingController _provinsiController;
  late TextEditingController _alamatController;
  late TextEditingController _kontakController;
  
  String _selectedStatus = 'Aktif';
  final List<String> _statusList = ['Aktif', 'Nonaktif'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.dojo?.name ?? '');
    _idController = TextEditingController(text: widget.dojo?.id ?? '');
    _kotaController = TextEditingController(text: widget.dojo?.kota ?? '');
    _provinsiController = TextEditingController(text: widget.dojo?.provinsi ?? '');
    _alamatController = TextEditingController(text: widget.dojo?.summary.alamat ?? '');
    _kontakController = TextEditingController(text: widget.dojo?.summary.telepon ?? '');
    
    if (widget.dojo != null) {
      _selectedStatus = widget.dojo!.status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _kotaController.dispose();
    _provinsiController.dispose();
    _alamatController.dispose();
    _kontakController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.dojo == null ? 'Tambah Dojo Baru' : 'Edit Data Dojo',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, size: 20, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const Divider(height: 32),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'ID Dojo',
                              controller: _idController,
                              hint: 'Contoh: DOJO-001',
                              icon: LucideIcons.hash,
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              label: 'Nama Dojo',
                              controller: _nameController,
                              hint: 'Masukkan nama dojo',
                              icon: LucideIcons.home,
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Kota',
                              controller: _kotaController,
                              hint: 'Contoh: Pasuruan',
                              icon: LucideIcons.map,
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              label: 'Provinsi',
                              controller: _provinsiController,
                              hint: 'Contoh: Jawa Timur',
                              icon: LucideIcons.map,
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Alamat Lengkap',
                        controller: _alamatController,
                        hint: 'Alamat jalan, nomor, dll',
                        icon: LucideIcons.mapPin,
                        validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Kontak Telepon',
                              controller: _kontakController,
                              hint: 'No. Telp Dojo',
                              icon: LucideIcons.phone,
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildDropdownField(
                              label: 'Status',
                              value: _selectedStatus,
                              items: _statusList,
                              onChanged: (v) => setState(() => _selectedStatus = v!),
                              icon: LucideIcons.activity,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      widget.dojo == null ? 'Simpan Dojo' : 'Simpan Perubahan',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
            prefixIcon: Icon(icon, size: 18, color: AppColors.textSecondary),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          onChanged: onChanged,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 18, color: AppColors.textSecondary),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
          ),
        ),
      ],
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final dojo = DojoModel(
        id: _idController.text,
        name: _nameController.text,
        kota: _kotaController.text,
        provinsi: _provinsiController.text,
        pengurus: widget.dojo?.pengurus ?? 'Belum Ditentukan',
        jumlahPelatih: widget.dojo?.jumlahPelatih ?? 0,
        jumlahAtlet: widget.dojo?.jumlahAtlet ?? 0,
        status: _selectedStatus,
        imageUrl: widget.dojo?.imageUrl ?? 'https://api.dicebear.com/7.x/initials/png?seed=${_nameController.text}',
        lokasiLabel: '${_kotaController.text}, ${_provinsiController.text}',
        summary: widget.dojo?.summary ?? DojoSummaryDetail(
          namaSingkat: _nameController.text.split(' ').last,
          alamat: _alamatController.text,
          telepon: _kontakController.text,
          email: '',
          tahunBerdiri: '',
          ketua: '',
          sekretaris: '',
          bendahara: '',
          totalAtlet: 0,
          totalPelatih: 0,
          totalPengurus: 0,
          jadwalAktif: 0,
        ),
      );
      widget.onSave(dojo);
      Navigator.pop(context);
    }
  }
}
