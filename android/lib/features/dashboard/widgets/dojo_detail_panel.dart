import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/dojo_model.dart';

class DojoDetailPanel extends StatefulWidget {
  final DojoModel dojo;
  final VoidCallback onClose;

  const DojoDetailPanel({
    super.key,
    required this.dojo,
    required this.onClose,
  });

  @override
  State<DojoDetailPanel> createState() => _DojoDetailPanelState();
}

class _DojoDetailPanelState extends State<DojoDetailPanel> {
  static const _tabs = [
    'Ringkasan',
    'Pelatih',
    'Atlet',
    'Jadwal Latihan',
    'Keuangan',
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
            width: 200,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: _buildLeftPanel(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: _buildRightPanel()),
        ],
      ),
    );
  }

  Widget _buildLeftPanel() {
    final dojo = widget.dojo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            dojo.imageUrl,
            height: 110,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 110,
              color: AppColors.primary.withValues(alpha: 0.08),
              child: const Icon(LucideIcons.home, size: 40, color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                dojo.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: dojo.isAktif ? const Color(0xFFE8F8F0) : const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                dojo.status,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: dojo.isAktif ? const Color(0xFF27AE60) : AppColors.error,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(LucideIcons.mapPin, size: 12, color: AppColors.textLight),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                dojo.lokasiLabel,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(vertical: 8),
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('Edit Dojo', style: TextStyle(fontSize: 12, color: AppColors.textPrimary)),
        ),
        const SizedBox(height: 6),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 0,
          ),
          child: const Text(
            'Lihat Detail Lengkap',
            style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ],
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
            child: _selectedTab == 0 ? _buildRingkasan() : _placeholderTab(),
          ),
        ),
      ],
    );
  }

  Widget _placeholderTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(
          '${_tabs[_selectedTab]} — konten segera hadir',
          style: const TextStyle(color: AppColors.textLight, fontSize: 12),
        ),
      ),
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

  Widget _buildRingkasan() {
    final dojo = widget.dojo;
    final s = dojo.summary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoSection('Informasi Dojo', {
                'Nama Dojo': dojo.name,
                'Nama Singkat': s.namaSingkat,
                'Alamat': s.alamat,
                'Telepon': s.telepon,
                'Email': s.email,
                'Tahun Berdiri': s.tahunBerdiri,
              }),
              const SizedBox(height: 12),
              _infoSection('Pengurus', {
                'Ketua': s.ketua,
                'Sekretaris': s.sekretaris,
                'Bendahara': s.bendahara,
              }),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Statistik',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _statBox('${s.totalAtlet}', 'Total Atlet', const Color(0xFF8E44AD)),
                  const SizedBox(width: 8),
                  _statBox('${s.totalPelatih}', 'Pelatih', const Color(0xFF2980B9)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _statBox('${s.totalPengurus}', 'Pengurus', const Color(0xFFE67E22)),
                  const SizedBox(width: 8),
                  _statBox('${s.jadwalAktif}', 'Jadwal Aktif', const Color(0xFF27AE60)),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Peta Lokasi',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 100,
                  width: double.infinity,
                  color: const Color(0xFFE8EEF2),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          LucideIcons.mapPin,
                          size: 28,
                          color: AppColors.primary.withValues(alpha: 0.5),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Text(
                            dojo.name,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statBox(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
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
                Text(e.key, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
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
