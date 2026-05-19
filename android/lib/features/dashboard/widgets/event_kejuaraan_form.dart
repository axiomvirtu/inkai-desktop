import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/championship_model.dart';
import 'dart:math';

class EventKejuaraanForm extends StatefulWidget {
  final ChampionshipEvent? event;
  final Function(ChampionshipEvent) onSave;

  const EventKejuaraanForm({super.key, this.event, required this.onSave});

  @override
  State<EventKejuaraanForm> createState() => _EventKejuaraanFormState();
}

class _EventKejuaraanFormState extends State<EventKejuaraanForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _venueController;
  late TextEditingController _biayaController;
  late TextEditingController _kontakController;
  late TextEditingController _deskripsiController;

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 2));
  DateTime _deadlineDate = DateTime.now().subtract(const Duration(days: 5));

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.event?.name ?? '');
    _venueController = TextEditingController(text: widget.event?.venue ?? '');
    _biayaController = TextEditingController(text: widget.event?.biayaPendaftaran ?? 'Rp 250.000');
    _kontakController = TextEditingController(text: widget.event?.kontakPanitia ?? '');
    _deskripsiController = TextEditingController(text: widget.event?.deskripsi ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _venueController.dispose();
    _biayaController.dispose();
    _kontakController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime initial, Function(DateTime) onPicked) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) onPicked(picked);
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
                    widget.event == null ? 'Tambah Event Kejuaraan' : 'Edit Event',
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
                      _field(
                        label: 'Nama Kejuaraan',
                        child: TextFormField(
                          controller: _nameController,
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                          style: const TextStyle(fontSize: 13),
                          decoration: _dec('Contoh: Kejuaraan Karate Terbuka 2026', LucideIcons.trophy),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _field(
                        label: 'Venue / Lokasi',
                        child: TextFormField(
                          controller: _venueController,
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                          style: const TextStyle(fontSize: 13),
                          decoration: _dec('Contoh: GOR Jayabaya', LucideIcons.mapPin),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              label: 'Tanggal Mulai',
                              child: _datePickerField(_startDate, (d) => setState(() => _startDate = d)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _field(
                              label: 'Tanggal Selesai',
                              child: _datePickerField(_endDate, (d) => setState(() => _endDate = d)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              label: 'Deadline Pendaftaran',
                              child: _datePickerField(_deadlineDate, (d) => setState(() => _deadlineDate = d)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _field(
                              label: 'Biaya Pendaftaran',
                              child: TextFormField(
                                controller: _biayaController,
                                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                                style: const TextStyle(fontSize: 13),
                                decoration: _dec('Contoh: Rp 250.000', LucideIcons.wallet),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _field(
                        label: 'Kontak Panitia',
                        child: TextFormField(
                          controller: _kontakController,
                          validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                          style: const TextStyle(fontSize: 13),
                          decoration: _dec('Contoh: 081234567890 (Sensei Ahmad)', LucideIcons.phone),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _field(
                        label: 'Deskripsi Singkat',
                        child: TextFormField(
                          controller: _deskripsiController,
                          maxLines: 3,
                          style: const TextStyle(fontSize: 13),
                          decoration: _dec('Informasi tambahan mengenai kejuaraan...', LucideIcons.alignLeft),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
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
                      widget.event == null ? 'Simpan Event' : 'Simpan Perubahan',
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

  Widget _datePickerField(DateTime date, Function(DateTime) onPicked) {
    return InkWell(
      onTap: () => _pickDate(date, onPicked),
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
            Text('${date.day} ${_getMonthName(date.month)} ${date.year}', style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final event = ChampionshipEvent(
        id: widget.event?.id ?? 'EV-${Random().nextInt(10000)}',
        name: _nameController.text,
        venue: _venueController.text,
        tanggalMulai: '${_startDate.day} ${_getMonthName(_startDate.month)} ${_startDate.year}',
        tanggalSelesai: '${_endDate.day} ${_getMonthName(_endDate.month)} ${_endDate.year}',
        status: widget.event?.status ?? 'Pendaftaran Dibuka',
        registrationDeadline: '${_deadlineDate.day} ${_getMonthName(_deadlineDate.month)} ${_deadlineDate.year}',
        biayaPendaftaran: _biayaController.text,
        kontakPanitia: _kontakController.text,
        deskripsi: _deskripsiController.text,
        pendaftaranDibuka: widget.event?.pendaftaranDibuka ?? true,
        registrations: widget.event?.registrations ?? [],
        results: widget.event?.results ?? [],
      );
      widget.onSave(event);
      Navigator.pop(context);
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }
}
