import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/onesignal_service.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';

class NotificationManagementScreen extends StatefulWidget {
  const NotificationManagementScreen({super.key});

  @override
  State<NotificationManagementScreen> createState() => _NotificationManagementScreenState();
}

class _NotificationManagementScreenState extends State<NotificationManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  // Biaya Inputs
  final _feeLabelController = TextEditingController();
  final _feeAmountController = TextEditingController();

  // Form State
  List<String> _selectedRoles = ['Semua'];
  String _selectedType = 'Ujian Sabuk';
  bool _hasFee = false;
  List<Map<String, dynamic>> _fees = [];
  DateTime? _dueDate;
  DateTime? _eventDate;

  bool _isSending = false;
  Future<List<dynamic>>? _notificationsFuture;

  List<String> get _roleOptions {
    final role = AppSession.role;
    if (role == AppRole.pengurusKabupaten) {
      return ['Pengurus Kabupaten', 'Pengurus Dojo'];
    } else if (role == AppRole.pengurusDojo) {
      return ['Pelatih', 'Orang Tua / Wali'];
    }
    return ['Semua', 'Pengurus Kabupaten', 'Pengurus Dojo', 'Pelatih', 'Orang Tua / Wali'];
  }

  final List<String> _typeOptions = ['Ujian Sabuk', 'Kejuaraan', 'Event', 'Umum'];

  @override
  void initState() {
    super.initState();
    _refreshNotifications();
    
    final options = _roleOptions;
    if (options.contains('Semua')) {
      _selectedRoles = ['Semua'];
    } else {
      _selectedRoles = [options.first];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _feeLabelController.dispose();
    _feeAmountController.dispose();
    super.dispose();
  }

  void _refreshNotifications() {
    setState(() {
      _notificationsFuture = OneSignalService.fetchNotifications();
    });
  }

  Future<void> _selectDate(BuildContext context, bool isDueDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isDueDate) {
          _dueDate = picked;
        } else {
          _eventDate = picked;
        }
      });
    }
  }

  void _addFee() {
    final label = _feeLabelController.text.trim();
    final amountText = _feeAmountController.text.trim();

    if (label.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama jenis biaya tidak boleh kosong'), backgroundColor: Colors.orange),
      );
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nominal biaya yang valid'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() {
      _fees.add({'label': label, 'amount': amount});
      _feeLabelController.clear();
      _feeAmountController.clear();
    });
  }

  void _removeFee(int index) {
    setState(() {
      _fees.removeAt(index);
    });
  }

  void _sendNotification() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSending = true);
    final title = _titleController.text.trim();
    final baseMessage = _messageController.text.trim();

    // Construct a premium formatted announcement message
    final buffer = StringBuffer();
    buffer.writeln('📢 *PENGUMUMAN [$_selectedType]*');
    if (AppSession.role == AppRole.pengurusDojo && AppSession.dojoName != null) {
      buffer.writeln('🏫 Dojo Asal: ${AppSession.dojoName}');
    }
    buffer.writeln('Target Penerima: ${_selectedRoles.join(', ')}');
    
    if (_eventDate != null) {
      buffer.writeln('📅 Tanggal Pelaksanaan: ${_eventDate!.day}/${_eventDate!.month}/${_eventDate!.year}');
    }

    if (_hasFee && _fees.isNotEmpty) {
      buffer.writeln('\n💳 Rincian Biaya:');
      for (var f in _fees) {
        final amountFormatted = f['amount'].toStringAsFixed(0).replaceAllMapped(
              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
              (Match m) => '${m[1]}.',
            );
        buffer.writeln('• ${f['label']}: Rp $amountFormatted');
      }
      if (_dueDate != null) {
        buffer.writeln('⏰ Batas Pembayaran: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}');
      }
    }

    buffer.writeln('\n$baseMessage');

    try {
      final success = await OneSignalService.sendNotification(title, buffer.toString(), targetRoles: _selectedRoles);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pengumuman push berhasil dikirim!'),
              backgroundColor: Colors.green,
            ),
          );
          _titleController.clear();
          _messageController.clear();
          setState(() {
            _fees.clear();
            _hasFee = false;
            _dueDate = null;
            _eventDate = null;
            final options = _roleOptions;
            if (options.contains('Semua')) {
              _selectedRoles = ['Semua'];
            } else {
              _selectedRoles = [options.first];
            }
            _selectedType = 'Ujian Sabuk';
          });
          _refreshNotifications();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal mengirim pengumuman push.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Widget _buildFormContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(LucideIcons.bellRing, color: AppColors.primary, size: 24),
            SizedBox(width: 12),
            Text(
              'Kirim Pengumuman Baru',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Buat pengumuman pintar bertarget dengan opsi biaya dan lampiran otomatis.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const Divider(height: 32),

        // 1. Judul Pengumuman
        const Text(
          '1. Judul Pengumuman',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: 'Masukkan judul pengumuman...',
            hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          validator: (val) => val == null || val.trim().isEmpty ? 'Judul tidak boleh kosong' : null,
        ),
        const SizedBox(height: 20),

        // 2. Role Target
        const Text(
          '2. Role yang Diberi Notifikasi',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _roleOptions.map((role) {
            final isSelected = _selectedRoles.contains(role);
            return FilterChip(
              selected: isSelected,
              label: Text(role, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
              selectedColor: AppColors.primary.withValues(alpha: 0.15),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(color: isSelected ? AppColors.primary : AppColors.textSecondary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
              ),
              onSelected: (selected) {
                setState(() {
                  if (role == 'Semua') {
                    _selectedRoles = ['Semua'];
                  } else {
                    _selectedRoles.remove('Semua');
                    if (selected) {
                      _selectedRoles.add(role);
                    } else {
                      _selectedRoles.remove(role);
                    }
                    if (_selectedRoles.isEmpty) {
                      final options = _roleOptions;
                      if (options.contains('Semua')) {
                        _selectedRoles = ['Semua'];
                      } else {
                        _selectedRoles = [options.first];
                      }
                    }
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // 3. Jenis Notifikasi
        const Text(
          '3. Jenis Notifikasi',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedType,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          items: _typeOptions.map((t) {
            return DropdownMenuItem(
              value: t,
              child: Text(t, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() => _selectedType = val);
            }
          },
        ),
        const SizedBox(height: 20),

        // 4. Apakah ada Biaya?
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '4. Apakah Ada Biaya Pembayaran?',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            Switch(
              value: _hasFee,
              activeColor: AppColors.primary,
              onChanged: (val) {
                setState(() {
                  _hasFee = val;
                  if (!val) {
                    _fees.clear();
                    _dueDate = null;
                  }
                });
              },
            ),
          ],
        ),
        if (_hasFee) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tambah Jenis Pembayaran', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _feeLabelController,
                        decoration: InputDecoration(
                          hintText: 'Jenis Biaya (cth: Pendaftaran)',
                          hintStyle: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _feeAmountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Nominal (Rp)',
                          hintStyle: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _addFee,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Icon(LucideIcons.plus, size: 14),
                    ),
                  ],
                ),
                if (_fees.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Daftar Rincian Pembayaran:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _fees.length,
                    itemBuilder: (context, idx) {
                      final f = _fees[idx];
                      final amountFormatted = f['amount'].toStringAsFixed(0).replaceAllMapped(
                            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                            (Match m) => '${m[1]}.',
                          );
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.border)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(f['label'], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            Row(
                              children: [
                                Text('Rp $amountFormatted', style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () => _removeFee(idx),
                                  icon: const Icon(LucideIcons.trash2, size: 12, color: AppColors.error),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 16),
                // Tanggal Batas Pembayaran
                const Text('Batas Pembayaran:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _selectDate(context, true),
                  icon: const Icon(LucideIcons.calendar, size: 12),
                  label: Text(
                    _dueDate == null
                        ? 'Pilih Batas Pembayaran'
                        : 'Batas Pembayaran: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(40),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    side: const BorderSide(color: AppColors.border),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),

        // 5. Tanggal Pelaksanaan
        const Text(
          '5. Tanggal Pelaksanaan',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _selectDate(context, false),
          icon: const Icon(LucideIcons.calendar, size: 14),
          label: Text(
            _eventDate == null
                ? 'Pilih Tanggal Pelaksanaan'
                : 'Tanggal Pelaksanaan: ${_eventDate!.day}/${_eventDate!.month}/${_eventDate!.year}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            side: const BorderSide(color: AppColors.border),
            foregroundColor: AppColors.primary,
          ),
        ),
        const SizedBox(height: 24),

        // 6. Isi Pengumuman
        const Text(
          '6. Isi Pengumuman / Pesan Lengkap',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _messageController,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: 'Ketik pesan pengumuman lengkap Anda di sini...',
            hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.all(14),
          ),
          validator: (val) => val == null || val.trim().isEmpty ? 'Pesan tidak boleh kosong' : null,
        ),
        const SizedBox(height: 28),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _isSending ? null : _sendNotification,
            icon: _isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(LucideIcons.send, size: 16),
            label: Text(
              _isSending ? 'Mengirim Pengumuman...' : 'Kirim Pengumuman Sekarang',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Row(
          children: [
            Icon(LucideIcons.history, color: AppColors.textPrimary, size: 20),
            SizedBox(width: 8),
            Text(
              'Riwayat Pengumuman',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: _refreshNotifications,
          icon: const Icon(LucideIcons.refreshCw, size: 14),
          tooltip: 'Refresh Riwayat',
          style: IconButton.styleFrom(
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryList({required bool shrinkWrap}) {
    return FutureBuilder<List<dynamic>>(
      future: _notificationsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Gagal memuat riwayat: ${snapshot.error}',
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          );
        }
        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.mailOpen, size: 36, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text(
                  'Belum ada pengumuman terkirim.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: shrinkWrap,
          physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
          itemCount: list.length,
          itemBuilder: (context, index) {
            final item = list[index];
            final headings = item['headings'] as Map?;
            final contents = item['contents'] as Map?;
            final title = headings?['en'] ?? headings?.values.firstOrNull ?? 'Tanpa Judul';
            final body = contents?['en'] ?? contents?.values.firstOrNull ?? 'Tanpa Isi';
            final sendDate = item['queued_at'] != null
                ? DateTime.fromMillisecondsSinceEpoch((item['queued_at'] as int) * 1000)
                : null;
            final dateStr = sendDate != null
                ? '${sendDate.day}/${sendDate.month}/${sendDate.year} ${sendDate.hour.toString().padLeft(2, '0')}:${sendDate.minute.toString().padLeft(2, '0')}'
                : 'Baru saja';
            final successful = item['successful'] ?? 0;

            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dateStr,
                          style: const TextStyle(fontSize: 10, color: AppColors.textLight, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.check, color: Colors.green, size: 10),
                              const SizedBox(width: 4),
                              Text(
                                'Terkirim: $successful',
                                style: const TextStyle(fontSize: 9, color: Colors.green, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      body,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 950;
          if (isDesktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Card(
                        color: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Form(
                            key: _formKey,
                            child: _buildFormContent(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHistoryHeader(),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _buildHistoryList(shrinkWrap: false),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          } else {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Form(
                          key: _formKey,
                          child: _buildFormContent(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildHistoryHeader(),
                    const SizedBox(height: 16),
                    _buildHistoryList(shrinkWrap: true),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
