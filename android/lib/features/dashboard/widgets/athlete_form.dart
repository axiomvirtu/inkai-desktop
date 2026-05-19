import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/athlete_model.dart';
import '../providers/dojo_provider.dart';
import '../providers/pelatih_provider.dart';

class AthleteForm extends StatefulWidget {
  final AthleteModel? athlete;
  final Function(AthleteModel) onSave;

  const AthleteForm({super.key, this.athlete, required this.onSave});

  @override
  State<AthleteForm> createState() => _AthleteFormState();
}

class _AthleteFormState extends State<AthleteForm> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _idController;
  late TextEditingController _dojoController;
  late TextEditingController _pelatihController;
  late TextEditingController _tglMasukController;
  
  String _selectedSabuk = 'Putih';
  String _selectedStatus = 'Aktif';
  String _selectedDan = 'DAN 1';

  final List<String> _sabukList = ['Putih', 'Kuning', 'Hijau', 'Biru', 'Cokelat', 'Hitam'];
  final List<String> _statusList = ['Aktif', 'Nonaktif', 'Mutasi', 'Berhenti'];
  final List<String> _danList = ['DAN 1', 'DAN 2', 'DAN 3', 'DAN 4', 'DAN 5', 'DAN 6', 'DAN 7', 'DAN 8', 'DAN 9', 'DAN 10'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.athlete?.name ?? '');
    _idController = TextEditingController(text: widget.athlete?.id ?? '');
    _dojoController = TextEditingController(text: widget.athlete?.dojo ?? '');
    _pelatihController = TextEditingController(text: widget.athlete?.pelatih ?? '');
    _tglMasukController = TextEditingController(text: widget.athlete?.tglMasuk ?? '');
    
    if (widget.athlete != null) {
      final String sabuk = widget.athlete!.sabuk;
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
        final String sabukTitleCase = sabuk.isNotEmpty 
            ? '${sabuk[0].toUpperCase()}${sabuk.substring(1).toLowerCase()}'
            : 'Putih';
        _selectedSabuk = _sabukList.contains(sabukTitleCase) ? sabukTitleCase : 'Putih';
      }
      _selectedStatus = _statusList.contains(widget.athlete!.status) ? widget.athlete!.status : 'Aktif';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _dojoController.dispose();
    _pelatihController.dispose();
    _tglMasukController.dispose();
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
                    widget.athlete == null ? 'Tambah Atlet Baru' : 'Edit Data Atlet',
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
                              label: 'NIA / ID Atlet',
                              controller: _idController,
                              hint: 'Contoh: NIA-001',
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
                              hint: 'Nama dojo asal',
                              icon: LucideIcons.home,
                              options: DojoProvider.instance.dojos.map((d) => d.name).toSet(),
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildAutocompleteField(
                              label: 'Pelatih',
                              controller: _pelatihController,
                              hint: 'Nama pelatih utama',
                              icon: LucideIcons.userCheck,
                              options: PelatihProvider.instance.pelatih.map((p) => p.name).toSet(),
                              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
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
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Tanggal Masuk',
                        controller: _tglMasukController,
                        hint: 'Contoh: 12 Mei 2024',
                        icon: LucideIcons.calendar,
                        validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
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
                      widget.athlete == null ? 'Simpan Atlet' : 'Simpan Perubahan',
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
      final athlete = AthleteModel(
        id: _idController.text,
        name: _nameController.text,
        dojo: _dojoController.text,
        sabuk: finalSabuk,
        sabukLabel: 'Sabuk $finalSabuk',
        sabukColor: _getSabukColor(_selectedSabuk),
        pelatih: _pelatihController.text,
        tglMasuk: _tglMasukController.text,
        status: _selectedStatus,
        avatarUrl: widget.athlete?.avatarUrl ?? 'https://api.dicebear.com/7.x/avataaars/png?seed=${_nameController.text}',
        profile: widget.athlete?.profile ?? const AthleteProfileDetail(
          tempatTanggalLahir: '',
          jenisKelamin: '',
          golonganDarah: '',
          alamat: '',
          email: '',
          noHp: '',
          sekolah: '',
          ayah: '',
          ibu: '',
          emailOrtu: '',
          kontakDaruratNama: '',
          kontakDaruratHubungan: '',
          kontakDaruratHp: '',
          alergi: '',
          riwayatCedera: '',
        ),
      );
      widget.onSave(athlete);
      Navigator.pop(context);
    }
  }

  Color _getSabukColor(String sabuk) {
    switch (sabuk) {
      case 'Putih': return Colors.white;
      case 'Kuning': return Colors.yellow;
      case 'Hijau': return Colors.green;
      case 'Biru': return Colors.blue;
      case 'Cokelat': return Colors.brown;
      case 'Hitam': return Colors.black;
      default: return Colors.grey;
    }
  }
}
