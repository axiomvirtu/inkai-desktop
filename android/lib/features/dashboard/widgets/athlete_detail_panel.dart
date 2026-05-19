import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/athlete_model.dart';

class AthleteDetailPanel extends StatefulWidget {
  final AthleteModel athlete;
  final VoidCallback onClose;

  const AthleteDetailPanel({
    super.key,
    required this.athlete,
    required this.onClose,
  });

  @override
  State<AthleteDetailPanel> createState() => _AthleteDetailPanelState();
}

class _AthleteDetailPanelState extends State<AthleteDetailPanel> {
  static const _tabs = [
    'Profil',
    'Riwayat Sabuk',
    'Absensi',
    'Progress',
    'Pembayaran',
    'Prestasi',
    'Catatan',
    'Dokumen',
  ];

  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 148,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: _buildProfileCard(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: _buildRightPanel()),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    final athlete = widget.athlete;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              image: DecorationImage(
                image: NetworkImage(athlete.avatarUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            athlete.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            athlete.id,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              athlete.status,
              style: const TextStyle(
                color: Color(0xFF27AE60),
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: athlete.sabukColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  athlete.sabuk,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            athlete.dojo,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () {},
            child: const Text(
              'Lihat Kartu Anggota',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9,
                color: AppColors.textSecondary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 28,
          child: Row(
            children: [
              Expanded(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: List.generate(_tabs.length, (i) => _tabItem(_tabs[i], i)),
                ),
              ),
              IconButton(
                onPressed: widget.onClose,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: const Icon(LucideIcons.x, size: 18, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const Divider(height: 12, color: Color(0xFFE5E7EB)),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(right: 4),
            child: _selectedTab == 0
                ? _buildProfilContent()
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        '${_tabs[_selectedTab]} — konten segera hadir',
                        style: const TextStyle(color: AppColors.textLight, fontSize: 12),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _tabItem(String label, int index) {
    final active = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        margin: const EdgeInsets.only(right: 14),
        padding: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildProfilContent() {
    final p = widget.athlete.profile;
    final athlete = widget.athlete;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: _infoSection('Data Pribadi', {
            'Nama Lengkap': athlete.name,
            'Tempat, Tgl Lahir': p.tempatTanggalLahir,
            'Jenis Kelamin': p.jenisKelamin,
            'Gol. Darah': p.golonganDarah,
            'Alamat': p.alamat,
            'Email': p.email,
            'No. HP': p.noHp,
            'Sekolah': p.sekolah,
            'Tgl. Masuk': athlete.tglMasuk,
          }),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoSection('Orang Tua / Wali', {
                'Ayah': p.ayah,
                'Ibu': p.ibu,
                'Email': p.emailOrtu,
              }),
              const SizedBox(height: 12),
              _infoSection('Kontak Darurat', {
                'Nama': p.kontakDaruratNama,
                'Hubungan': p.kontakDaruratHubungan,
                'No. HP': p.kontakDaruratHp,
              }),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: _infoSection('Kesehatan', {
            'Alergi': p.alergi,
            'Riwayat Cedera': p.riwayatCedera,
          }),
        ),
      ],
    );
  }

  Widget _infoSection(String title, Map<String, String> fields) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ...fields.entries.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.key,
                  style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                ),
                const SizedBox(height: 2),
                Text(
                  e.value,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
