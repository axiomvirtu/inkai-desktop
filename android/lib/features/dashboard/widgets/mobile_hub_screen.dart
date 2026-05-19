import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/config/menu_registry.dart';
import '../../../core/config/role_features.dart';

class MobileHubScreen extends StatelessWidget {
  final String categoryTitle;
  final String categoryDesc;
  final List<MenuEntry> menuEntries;

  const MobileHubScreen({
    super.key,
    required this.categoryTitle,
    required this.categoryDesc,
    required this.menuEntries,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: CustomScrollView(
        slivers: [
          // Premium Header with dynamic HSL gradient matching INKAI style
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFE53E3E), // INKAI primary red
                    Color(0xFF9B2C2C), // Darker red
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    categoryTitle,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    categoryDesc,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Menu Grid
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.9,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final entry = menuEntries[i];
                  final details = _getMenuDetails(entry.id);

                  return _buildHubCard(
                    context,
                    entry: entry,
                    title: entry.label,
                    desc: details.desc,
                    icon: entry.icon,
                    startColor: details.startColor,
                    endColor: details.endColor,
                    iconColor: details.iconColor,
                  );
                },
                childCount: menuEntries.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHubCard(
    BuildContext context, {
    required MenuEntry entry,
    required String title,
    required String desc,
    required IconData icon,
    required Color startColor,
    required Color endColor,
    required Color iconColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => entry.buildScreen()),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Wrapper with sleek color scheme
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [startColor, endColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textLight,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _MenuVisualDetails _getMenuDetails(MenuId id) {
    switch (id) {
      case MenuId.atlet:
        return const _MenuVisualDetails(
          desc: 'Kelola pendaftaran, sabuk & data pribadi atlet.',
          startColor: Color(0xFFFFEBEB),
          endColor: Color(0xFFFFCDCD),
          iconColor: Color(0xFFC62828),
        );
      case MenuId.dojo:
        return const _MenuVisualDetails(
          desc: 'Kelola informasi kepengurusan & alamat dojo.',
          startColor: Color(0xFFE3F2FD),
          endColor: Color(0xFFBBDEFB),
          iconColor: Color(0xFF1565C0),
        );
      case MenuId.pelatih:
        return const _MenuVisualDetails(
          desc: 'Daftar pelatih aktif & sertifikasi kepelatihan.',
          startColor: Color(0xFFE8F5E9),
          endColor: Color(0xFFC8E6C9),
          iconColor: Color(0xFF2E7D32),
        );
      case MenuId.pengurus:
        return const _MenuVisualDetails(
          desc: 'Struktur organisasi & wewenang pengurus.',
          startColor: Color(0xFFECEFF1),
          endColor: Color(0xFFCFD8DC),
          iconColor: Color(0xFF37474F),
        );
      case MenuId.jadwalAbsensi:
        return const _MenuVisualDetails(
          desc: 'Jadwal latihan rutin, ujian & absensi kehadiran.',
          startColor: Color(0xFFF3E5F5),
          endColor: Color(0xFFE1BEE7),
          iconColor: Color(0xFF6A1B9A),
        );
      case MenuId.ujianSabuk:
        return const _MenuVisualDetails(
          desc: 'Pendaftaran ujian, kelulusan & kenaikan tingkat.',
          startColor: Color(0xFFFFF8E1),
          endColor: Color(0xFFFFE082),
          iconColor: Color(0xFFF57F17),
        );
      case MenuId.eventKejuaraan:
        return const _MenuVisualDetails(
          desc: 'Kelola event turnamen, partisipasi & perolehan medali.',
          startColor: Color(0xFFFFF3E0),
          endColor: Color(0xFFFFE0B2),
          iconColor: Color(0xFFE65100),
        );
      case MenuId.kirimNotifikasi:
        return const _MenuVisualDetails(
          desc: 'Kirim notifikasi broadcast & pengumuman ke orang tua.',
          startColor: Color(0xFFE0F7FA),
          endColor: Color(0xFFB2EBF2),
          iconColor: Color(0xFF00838F),
        );
      case MenuId.iuranPembayaran:
        return const _MenuVisualDetails(
          desc: 'Cek status iuran bulanan, tagihan & invoice.',
          startColor: Color(0xFFE8F5E9),
          endColor: Color(0xFFC8E6C9),
          iconColor: Color(0xFF2E7D32),
        );
      case MenuId.laporan:
        return const _MenuVisualDetails(
          desc: 'Ekspor laporan keuangan, rekap absensi & grafik.',
          startColor: Color(0xFFE0F2F1),
          endColor: Color(0xFFB2DFDB),
          iconColor: Color(0xFF00695C),
        );
      case MenuId.pengaturan:
        return const _MenuVisualDetails(
          desc: 'Konfigurasi aplikasi, hak akses & profil.',
          startColor: Color(0xFFF5F5F5),
          endColor: Color(0xFFE0E0E0),
          iconColor: Color(0xFF424242),
        );
      case MenuId.manajemenUser:
        return const _MenuVisualDetails(
          desc: 'Kelola akun masuk, wewenang operator & admin.',
          startColor: Color(0xFFE0F7FA),
          endColor: Color(0xFFB2EBF2),
          iconColor: Color(0xFF006064),
        );
      default:
        return const _MenuVisualDetails(
          desc: 'Kelola menu & fitur aplikasi INKAI.',
          startColor: Color(0xFFF5F5F5),
          endColor: Color(0xFFE0E0E0),
          iconColor: AppColors.primary,
        );
    }
  }
}

class _MenuVisualDetails {
  final String desc;
  final Color startColor;
  final Color endColor;
  final Color iconColor;

  const _MenuVisualDetails({
    required this.desc,
    required this.startColor,
    required this.endColor,
    required this.iconColor,
  });
}
