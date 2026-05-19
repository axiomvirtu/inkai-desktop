import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/belt_exam_model.dart';
import 'dart:math';

class UjianSabukForm extends StatefulWidget {
  final BeltExamSession? session;
  final Function(BeltExamSession) onSave;

  const UjianSabukForm({super.key, this.session, required this.onSave});

  @override
  State<UjianSabukForm> createState() => _UjianSabukFormState();
}

class _UjianSabukFormState extends State<UjianSabukForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _dojoController;
  late TextEditingController _pelatihController;
  late TextEditingController _biayaController;

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.session?.title ?? '');
    _dojoController = TextEditingController(text: widget.session?.dojo ?? '');
    _pelatihController = TextEditingController(text: widget.session?.pelatih ?? '');
    _biayaController = TextEditingController(text: widget.session?.biayaUjian ?? 'Rp 150.000');

    if (widget.session != null) {
      // Basic parsing to prefill date and time could be added here
      // For simplicity, using current date if editing
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dojoController.dispose();
    _pelatihController.dispose();
    _biayaController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.session == null ? 'Tambah Sesi Ujian Sabuk' : 'Edit Sesi Ujian',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, size: 20, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const Divider(height: 28),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Judul
                      _field(
                        label: 'Judul Ujian',
                        child: TextFormField(
                          controller: _titleController,
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                          style: const TextStyle(fontSize: 13),
                          decoration: _dec('Contoh: Ujian Kyu Semester Ganjil 2026', LucideIcons.fileText),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Dojo
                      _field(
                        label: 'Dojo',
                        child: TextFormField(
                          controller: _dojoController,
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                          style: const TextStyle(fontSize: 13),
                          decoration: _dec('Contoh: Dojo Pasuruan', LucideIcons.home),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Pelatih
                      _field(
                        label: 'Pelatih Penguji',
                        child: TextFormField(
                          controller: _pelatihController,
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                          style: const TextStyle(fontSize: 13),
                          decoration: _dec('Contoh: Sensei Budi', LucideIcons.userCheck),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Tanggal & Jam
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              label: 'Tanggal',
                              child: InkWell(
                                onTap: _pickDate,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(8),
                                    color: const Color(0xFFF9FAFB),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(LucideIcons.calendar, size: 16, color: AppColors.textSecondary),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _field(
                              label: 'Waktu Mulai',
                              child: InkWell(
                                onTap: _pickTime,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(8),
                                    color: const Color(0xFFF9FAFB),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(LucideIcons.clock, size: 16, color: AppColors.textSecondary),
                                      const SizedBox(width: 8),
                                      Text(
                                        _selectedTime.format(context),
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Biaya
                      _field(
                        label: 'Biaya Ujian',
                        child: TextFormField(
                          controller: _biayaController,
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                          style: const TextStyle(fontSize: 13),
                          decoration: _dec('Contoh: Rp 150.000', LucideIcons.wallet),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Buttons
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
                      elevation: 0,
                    ),
                    child: Text(
                      widget.session == null ? 'Simpan Sesi' : 'Simpan Perubahan',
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

  Widget _field({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  InputDecoration _dec(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
        prefixIcon: Icon(icon, size: 16, color: AppColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
      );

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final session = BeltExamSession(
        id: widget.session?.id ?? 'BS-${Random().nextInt(10000)}',
        title: _titleController.text,
        dojo: _dojoController.text,
        tanggal: '${_selectedDate.day} ${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
        waktu: '${_selectedTime.format(context)} - Selesai',
        pelatih: _pelatihController.text,
        status: widget.session?.status ?? 'Pendaftaran Dibuka',
        totalPeserta: widget.session?.totalPeserta ?? 0,
        biayaUjian: _biayaController.text,
        jatuhTempoPembayaran: '${_selectedDate.day - 3} ${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
        participants: widget.session?.participants ?? [],
      );
      widget.onSave(session);
      Navigator.pop(context);
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }
}
