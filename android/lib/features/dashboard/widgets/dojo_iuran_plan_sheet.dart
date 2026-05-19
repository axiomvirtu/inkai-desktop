import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../data/payment_store.dart';
import '../models/payment_model.dart';

/// Form tambah / ubah paket iuran dojo (pengurus).
Future<void> showDojoIuranPlanSheet(
  BuildContext context, {
  required String dojoId,
  required String dojoName,
  DojoIuranPlan? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _DojoIuranPlanForm(
      dojoId: dojoId,
      dojoName: dojoName,
      existing: existing,
    ),
  );
}

class _DojoIuranPlanForm extends StatefulWidget {
  final String dojoId;
  final String dojoName;
  final DojoIuranPlan? existing;

  const _DojoIuranPlanForm({
    required this.dojoId,
    required this.dojoName,
    this.existing,
  });

  @override
  State<_DojoIuranPlanForm> createState() => _DojoIuranPlanFormState();
}

class _DojoIuranPlanFormState extends State<_DojoIuranPlanForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _ketCtrl;
  late final TextEditingController _targetCtrl;
  late IuranBillingFrequency _frequency;
  late bool _autoGenerate;
  late int _dueDay;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _amountCtrl = TextEditingController(text: e?.amountLabel ?? 'Rp 150.000');
    _ketCtrl = TextEditingController(text: e?.keterangan ?? '');
    _targetCtrl = TextEditingController(text: e?.targetCategory ?? 'Semua Atlet');
    _frequency = e?.frequency ?? IuranBillingFrequency.bulanan;
    _autoGenerate = e?.autoGenerate ?? true;
    _dueDay = e?.dueDayOfMonth ?? 30;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _ketCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEdit ? 'Ubah Paket Iuran' : 'Tambah Paket Iuran',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, size: 20),
                  ),
                ],
              ),
              Text(
                widget.dojoName,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration: _dec('Nama paket', 'Contoh: Iuran Reguler Remaja'),
                style: const TextStyle(fontSize: 12),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _targetCtrl,
                decoration: _dec(
                  'Untuk siapa (kategori)',
                  'Pilih preset atau ketik sendiri',
                ),
                style: const TextStyle(fontSize: 12),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Kategori wajib diisi' : null,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: iuranTargetCategoryPresets.map((preset) {
                  return ActionChip(
                    label: Text(preset, style: const TextStyle(fontSize: 10)),
                    onPressed: () => setState(() => _targetCtrl.text = preset),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<IuranBillingFrequency>(
                initialValue: _frequency,
                decoration: _dec('Frekuensi pembayaran', null),
                items: IuranBillingFrequency.values
                    .map(
                      (f) => DropdownMenuItem(
                        value: f,
                        child: Text(
                          'Rutin ${f.label.toLowerCase()}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _frequency = v);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _amountCtrl,
                decoration: _dec('Nominal per periode', 'Rp 150.000'),
                style: const TextStyle(fontSize: 12),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nominal wajib diisi' : null,
              ),
              const SizedBox(height: 10),
              if (_frequency == IuranBillingFrequency.bulanan) ...[
                DropdownButtonFormField<int>(
                  initialValue: _dueDay,
                  decoration: _dec('Jatuh tempo (tanggal)', null),
                  items: List.generate(
                    28,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text('Tanggal ${i + 1}', style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                  onChanged: (v) {
                    if (v != null) setState(() => _dueDay = v);
                  },
                ),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: _ketCtrl,
                maxLines: 2,
                decoration: _dec('Keterangan (opsional)', null),
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Terbitkan tagihan otomatis',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  _frequency == IuranBillingFrequency.bulanan
                      ? 'Setiap bulan sistem membuat tagihan untuk atlet dalam kategori ini.'
                      : 'Setiap minggu sistem membuat tagihan untuk atlet dalam kategori ini.',
                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                ),
                value: _autoGenerate,
                activeThumbColor: AppColors.primary,
                onChanged: (v) => setState(() => _autoGenerate = v),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                  ),
                  child: Text(
                    _isEdit ? 'Simpan Perubahan' : 'Tambah Paket',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec(String label, String? hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final store = PaymentStore.instance;
    final now = DateTime.now();
    final amount = _amountCtrl.text.trim();
    final plan = DojoIuranPlan(
      id: widget.existing?.id ?? 'PLAN-${now.millisecondsSinceEpoch}',
      dojoId: widget.dojoId,
      dojoName: widget.dojoName,
      name: _nameCtrl.text.trim(),
      targetCategory: _targetCtrl.text.trim(),
      frequency: _frequency,
      amountLabel: amount,
      keterangan: _ketCtrl.text.trim(),
      autoGenerate: _autoGenerate,
      isActive: widget.existing?.isActive ?? true,
      dueDayOfMonth: _dueDay,
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    if (_isEdit) {
      store.updateIuranPlan(plan);
    } else {
      store.addIuranPlan(plan);
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEdit ? 'Paket iuran diperbarui' : 'Paket iuran ditambahkan'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
