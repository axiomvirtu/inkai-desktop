import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/admin_page_shell.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  bool _notifEmail = true;
  bool _notifPush = true;
  bool _autoIuran = true;
  bool _reminderJatuhTempo = true;
  bool _duaFaktor = false;
  String _bahasa = 'Indonesia';
  String _zonaWaktu = 'WIB (UTC+7)';

  @override
  Widget build(BuildContext context) {
    return AdminPageScaffold(
      searchHint: 'Cari pengaturan...',
      title: 'Pengaturan',
      breadcrumb: 'Dashboard  ›  Sistem  ›  Konfigurasi',
      body: AdminSplitPanel(
        left: Column(
          children: [
            _sectionUmum(),
            const SizedBox(height: 12),
            _sectionNotifikasi(),
          ],
        ),
        right: Column(
          children: [
            _sectionKeuangan(),
            const SizedBox(height: 12),
            _sectionKeamanan(),
          ],
        ),
      ),
    );
  }

  Widget _sectionUmum() {
    return AdminSectionCard(
      title: 'Umum',
      child: Column(
        children: [
          _dropdownTile(
            'Bahasa aplikasi',
            _bahasa,
            ['Indonesia', 'English'],
            (v) => setState(() => _bahasa = v),
            LucideIcons.languages,
          ),
          const Divider(height: 20),
          _dropdownTile(
            'Zona waktu',
            _zonaWaktu,
            ['WIB (UTC+7)', 'WITA (UTC+8)', 'WIT (UTC+9)'],
            (v) => setState(() => _zonaWaktu = v),
            LucideIcons.clock,
          ),
          const Divider(height: 20),
          _actionTile(
            'Logo & identitas organisasi',
            'Unggah logo INKAI pusat',
            LucideIcons.image,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _sectionNotifikasi() {
    return AdminSectionCard(
      title: 'Notifikasi',
      child: Column(
        children: [
          _switchTile(
            'Email ke pengurus',
            'Ringkasan mingguan tagihan & kegiatan',
            _notifEmail,
            (v) => setState(() => _notifEmail = v),
            LucideIcons.mail,
          ),
          const Divider(height: 16),
          _switchTile(
            'Push notification',
            'Alert jatuh tempo & ujian',
            _notifPush,
            (v) => setState(() => _notifPush = v),
            LucideIcons.bell,
          ),
          const Divider(height: 16),
          _switchTile(
            'Pengingat jatuh tempo',
            '3 hari sebelum batas bayar',
            _reminderJatuhTempo,
            (v) => setState(() => _reminderJatuhTempo = v),
            LucideIcons.alarmClock,
          ),
        ],
      ),
    );
  }

  Widget _sectionKeuangan() {
    return AdminSectionCard(
      title: 'Keuangan & Tagihan',
      child: Column(
        children: [
          _switchTile(
            'Generate iuran otomatis',
            'Terbitkan tagihan rutin per paket dojo',
            _autoIuran,
            (v) => setState(() => _autoIuran = v),
            LucideIcons.refreshCw,
          ),
          const Divider(height: 16),
          _actionTile(
            'Format mata uang',
            'Rupiah (IDR) · pemisah ribuan',
            LucideIcons.banknote,
            onTap: () {},
          ),
          const Divider(height: 16),
          _actionTile(
            'Template invoice',
            'Atur header, footer, dan tanda tangan',
            LucideIcons.fileText,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _sectionKeamanan() {
    return AdminSectionCard(
      title: 'Keamanan',
      child: Column(
        children: [
          _switchTile(
            'Autentikasi dua faktor',
            'Wajib untuk admin pusat',
            _duaFaktor,
            (v) => setState(() => _duaFaktor = v),
            LucideIcons.shieldCheck,
          ),
          const Divider(height: 16),
          _actionTile(
            'Kebijakan kata sandi',
            'Minimal 8 karakter, kombinasi huruf & angka',
            LucideIcons.key,
            onTap: () {},
          ),
          const Divider(height: 16),
          _actionTile(
            'Log aktivitas sistem',
            'Lihat riwayat login & perubahan data',
            LucideIcons.scrollText,
            onTap: () {},
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '142 entri',
                style: TextStyle(fontSize: 10, color: AppColors.info),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _iconBox(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }

  Widget _dropdownTile(
    String title,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _iconBox(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 48),
          child: SizedBox(
            width: double.infinity,
            height: 36,
            child: DropdownButtonFormField<String>(
              initialValue: value,
              isExpanded: true,
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: options
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionTile(
    String title,
    String subtitle,
    IconData icon, {
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _iconBox(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            trailing ??
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Icon(LucideIcons.chevronRight,
                      size: 18, color: AppColors.textLight),
                ),
          ],
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: AppColors.primary),
    );
  }
}
