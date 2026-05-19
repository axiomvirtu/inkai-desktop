import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/pengurus_provider.dart';

class PengurusStatsRow extends StatelessWidget {
  const PengurusStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;
    return ListenableBuilder(
      listenable: PengurusProvider.instance,
      builder: (context, _) {
        final total = PengurusProvider.instance.pengurus.length;
        final aktif = PengurusProvider.instance.pengurus.where((p) => p.status == 'Aktif').length;
        final nonAktif = total - aktif;

        final cards = [
          _StatCard(title: 'Total Pengurus', value: total.toString(), subtitle: 'Aktif: $aktif', icon: LucideIcons.shield, iconColor: const Color(0xFFC62828), iconBg: const Color(0xFFFFEBEE), isMobile: isMobile),
          _StatCard(title: 'Pengurus Aktif', value: aktif.toString(), subtitle: total > 0 ? '${(aktif / total * 100).toStringAsFixed(1)}%' : '0%', icon: LucideIcons.checkCircle2, iconColor: const Color(0xFF27AE60), iconBg: const Color(0xFFE8F8F0), isMobile: isMobile),
          _StatCard(title: 'Nonaktif', value: nonAktif.toString(), subtitle: total > 0 ? '${(nonAktif / total * 100).toStringAsFixed(1)}%' : '0%', icon: LucideIcons.userX, iconColor: const Color(0xFFE67E22), iconBg: const Color(0xFFFFF3E0), isMobile: isMobile),
          _StatCard(title: 'Baru (Bulan Ini)', value: '0', subtitle: '-', icon: LucideIcons.userPlus, iconColor: const Color(0xFF8E44AD), iconBg: const Color(0xFFF3E5F5), isMobile: isMobile),
          _StatCard(title: 'Pengurus / Dojo', value: '0', subtitle: '-', icon: LucideIcons.building2, iconColor: const Color(0xFF2980B9), iconBg: const Color(0xFFE3F2FD), isMobile: isMobile),
        ];

        if (isMobile) {
          return SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: cards.length,
              separatorBuilder: (context, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) => cards[i],
            ),
          );
        }

        return SizedBox(
          height: 68,
          child: Row(
            children: cards,
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final bool isMobile;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      width: isMobile ? 155 : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isMobile) {
      return cardContent;
    }
    return Expanded(child: cardContent);
  }
}
