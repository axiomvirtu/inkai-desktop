import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/pelatih_model.dart';
import '../providers/dojo_provider.dart';

class PelatihForm extends StatefulWidget {
  final PelatihModel? pelatih;
  final Function(PelatihModel) onSave;

  const PelatihForm({super.key, this.pelatih, required this.onSave});

  @override
  State<PelatihForm> createState() => _PelatihFormState();
}

class _PelatihFormState extends State<PelatihForm> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _idController;
  late TextEditingController _dojoController;
  late TextEditingController _spesialisasiController;
  late TextEditingController _telpController;
  
  String _selectedStatus = 'Aktif';
  String _selectedSabuk = 'Hitam';
  String _selectedDan = 'DAN 1';
  final List<String> _statusList = ['Aktif', 'Nonaktif'];
  final List<String> _sabukList = ['Cokelat', 'Hitam'];
  final List<String> _danList = ['DAN 1', 'DAN 2', 'DAN 3', 'DAN 4', 'DAN 5', 'DAN 6', 'DAN 7', 'DAN 8', 'DAN 9', 'DAN 10'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.pelatih?.name ?? '');
    _idController = TextEditingController(text: widget.pelatih?.id ?? '');
    _dojoController = TextEditingController(text: widget.pelatih?.dojo ?? '');
    _spesialisasiController = TextEditingController(text: widget.pelatih?.spesialisasi ?? '');
    _telpController = TextEditingController(text: widget.pelatih?.profile.noHp ?? '');
    
    if (widget.pelatih != null) {
      _selectedStatus = widget.pelatih!.status;
      final String sabuk = widget.pelatih!.sabuk;
      if (sabuk.startsWith('Hitam')) {
        _selectedSabuk = 'Hitam';
        final parts = sabuk.split(' ');
        if (parts.length >= 3 && parts[1] == 'DAN') {
          final danVal = 'DAN ${parts[2]}';
          if (_danList.contains(danVal)) {
            _selectedDan = danVal;
          }
        } else if (parts.length >= 2) {
          final danVal = parts.sublist(1).join(' ');
          if (danVal.startsWith('DAN')) {
            if (_danList.contains(danVal)) {
              _selectedDan = danVal;
            }
          } else {
            final parsedDan = 'DAN $danVal';
            if (_danList.contains(parsedDan)) {
              _selectedDan = parsedDan;
            }
          }
        }
      } else {
        _selectedSabuk = _sabukList.contains(sabuk) ? sabuk : 'Hitam';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _dojoController.dispose();
    _spesialisasiController.dispose();
    _telpController.dispose();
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
                    widget.pelatih == null ? 'Tambah Pelatih Baru' : 'Edit Data Pelatih',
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
                              label: 'NIP / ID Pelatih',
                              controller: _idController,
                              hint: 'Contoh: PLT-001',
                              icon: LucideIcons.hash,
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              label: 'Nama Lengkap',
                              controller: _nameController,
                              hint: 'Masukkan nama lengkap',
                              icon: LucideIcons.user,
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildAutocompleteField(
                              label: 'Dojo',
                              controller: _dojoController,
                              hint: 'Dojo tempat melatih',
                              icon: LucideIcons.home,
                              options: DojoProvider.instance.dojos.map((d) => d.name).toSet(),
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              label: 'No. Telepon',
                              controller: _telpController,
                              hint: 'Contoh: 08123456789',
                              icon: LucideIcons.phone,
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
                              label: 'Spesialisasi',
                              controller: _spesialisasiController,
                              hint: 'Contoh: Kata / Kumite',
                              icon: LucideIcons.award,
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildDropdownField(
                              label: 'Sabuk',
                              value: _selectedSabuk,
                              items: _sabukList,
                              onChanged: (v) => setState(() {
                                _selectedSabuk = v!;
                                if (_selectedSabuk != 'Hitam') {
                                  _selectedDan = 'DAN 1';
                                }
                              }),
                              icon: LucideIcons.award,
                            ),
                          ),
                          if (_selectedSabuk == 'Hitam') ...[
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildDropdownField(
                                label: 'Tingkat DAN',
                                value: _selectedDan,
                                items: _danList,
                                onChanged: (v) => setState(() => _selectedDan = v!),
                                icon: LucideIcons.award,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildDropdownField(
                        label: 'Status',
                        value: _selectedStatus,
                        items: _statusList,
                        onChanged: (v) => setState(() => _selectedStatus = v!),
                        icon: LucideIcons.activity,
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
                      widget.pelatih == null ? 'Simpan Pelatih' : 'Simpan Perubahan',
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

  Widget _buildAutocompleteField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Iterable<String> options,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Autocomplete<String>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            if (textEditingValue.text.isEmpty) {
              return options;
            }
            return options.where((String option) {
              return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
            });
          },
          onSelected: (String selection) {
            controller.text = selection;
          },
          fieldViewBuilder: (context, fieldTextEditingController, fieldFocusNode, onFieldSubmitted) {
            if (controller.text.isNotEmpty && fieldTextEditingController.text.isEmpty) {
              fieldTextEditingController.text = controller.text;
            }
            controller.addListener(() {
              if (controller.text != fieldTextEditingController.text) {
                fieldTextEditingController.text = controller.text;
              }
            });
            fieldTextEditingController.addListener(() {
              if (controller.text != fieldTextEditingController.text) {
                controller.text = fieldTextEditingController.text;
              }
            });
            return TextFormField(
              controller: fieldTextEditingController,
              focusNode: fieldFocusNode,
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
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 250,
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final option = options.elementAt(index);
                      return InkWell(
                        onTap: () => onSelected(option),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(option, style: const TextStyle(fontSize: 13)),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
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
      final String finalSabuk = _selectedSabuk == 'Hitam' ? 'Hitam $_selectedDan' : _selectedSabuk;
      final pelatih = PelatihModel(
        id: _idController.text,
        name: _nameController.text,
        dojo: _dojoController.text,
        sabuk: finalSabuk,
        sabukLabel: _selectedSabuk == 'Hitam' ? finalSabuk : 'Sabuk $_selectedSabuk',
        sabukColor: _selectedSabuk == 'Hitam' ? Colors.black : Colors.brown,
        spesialisasi: _spesialisasiController.text,
        tglBergabung: widget.pelatih?.tglBergabung ?? '12 Mei 2024',
        status: _selectedStatus,
        avatarUrl: widget.pelatih?.avatarUrl ?? 'https://api.dicebear.com/7.x/avataaars/png?seed=${_nameController.text}',
        profile: widget.pelatih?.profile ?? PelatihProfileDetail(
          tempatTanggalLahir: '',
          jenisKelamin: '',
          alamat: '',
          email: '',
          noHp: _telpController.text,
          sertifikasi: '',
          pengalaman: '',
          kontakDaruratNama: '',
          kontakDaruratHp: '',
        ),
      );
      widget.onSave(pelatih);
      Navigator.pop(context);
    }
  }
}
