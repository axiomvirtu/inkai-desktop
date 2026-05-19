import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/parent_child_model.dart';
import '../widgets/parent_child_switcher.dart';
import '../widgets/parent_children_scope.dart';
import '../widgets/parent_top_bar.dart';

class ParentProgressScreen extends StatelessWidget {
  const ParentProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = ParentChildrenScope.of(context);

    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        if (!notifier.hasChildren) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Column(
              children: [
                ParentTopBar(),
                Expanded(
                  child: ParentNoChildrenPlaceholder(
                    subtitle: 'Progress sabuk dan nilai akan tampil setelah anak terdaftar.',
                  ),
                ),
              ],
            ),
          );
        }
        final child = notifier.selected!;
        return DefaultTabController(
          key: ValueKey(child.id),
          length: 3,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: Column(
              children: [
                const ParentTopBar(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: ParentPageHeader(
                          title: 'Progress Anak',
                          subtitlePrefix: 'Absensi, sabuk, dan evaluasi',
                        ),
                      ),
                      const SizedBox(height: 12),
                      const TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        indicatorColor: AppColors.primary,
                        indicatorWeight: 3,
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.textSecondary,
                        labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        unselectedLabelStyle: TextStyle(fontSize: 12),
                        tabs: [
                          Tab(text: 'Ringkasan'),
                          Tab(text: 'Kehadiran'),
                          Tab(text: 'Evaluasi'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _RingkasanTab(child: child),
                            _KehadiranTab(child: child),
                            _EvaluasiTab(child: child),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RingkasanTab extends StatelessWidget {
  final ParentChildModel child;

  const _RingkasanTab({required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _beltCard(),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth > 700;
              final cards = [
                _miniStat('Kehadiran', child.attendancePercent, child.attendanceLabel, LucideIcons.calendarCheck, AppColors.success),
                _miniStat('Teknik', child.techniqueRating, 'Evaluasi terakhir', LucideIcons.target, const Color(0xFF2980B9)),
                _miniStat('Disiplin', child.disciplineGrade, 'Rata-rata bulan ini', LucideIcons.star, const Color(0xFFE67E22)),
              ];
              if (wide) {
                return Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(child: cards[i]),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    cards[i],
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text('Riwayat Kenaikan Sabuk', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _timelineItem(child.beltLabel, child.beltSince, true),
          _timelineItem('Sabuk sebelumnya', '—', false),
        ],
      ),
    );
  }

  Widget _beltCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: child.beltColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(LucideIcons.award, color: child.beltColor, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(child.beltLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Sejak ${child.beltSince}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Progress ke ${child.nextBeltLabel}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            child: LinearProgressIndicator(
              value: child.beltProgress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E7EB),
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${child.beltProgressPercent}% siap ujian', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              Text('Target: ${child.nextBeltTarget}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String title, String value, String sub, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(sub, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
        ],
      ),
    );
  }

  Widget _timelineItem(String belt, String date, bool current) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: current ? AppColors.primary.withValues(alpha: 0.06) : const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: current ? AppColors.primary.withValues(alpha: 0.3) : const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.award, size: 18, color: current ? AppColors.primary : AppColors.textLight),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(belt, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: current ? AppColors.primary : AppColors.textPrimary)),
                Text(date, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (current)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
              child: const Text('Saat ini', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

class _KehadiranTab extends StatelessWidget {
  final ParentChildModel child;

  const _KehadiranTab({required this.child});

  @override
  Widget build(BuildContext context) {
    final rows = _rowsForChild(child);
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: rows.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final (date, status, color) = rows[i];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.calendar, size: 18, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(date, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                child: Text(status, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
              ),
            ],
          ),
        );
      },
    );
  }

  List<(String, String, Color)> _rowsForChild(ParentChildModel child) {
    if (child.id == 'rio') {
      return const [
        ('Sel, 14 Mei', 'Hadir', AppColors.success),
        ('Sel, 07 Mei', 'Tidak Hadir', AppColors.error),
        ('Sel, 30 Apr', 'Hadir', AppColors.success),
      ];
    }
    if (child.id == 'sinta') {
      return const [
        ('Rab, 15 Mei', 'Hadir', AppColors.success),
        ('Rab, 08 Mei', 'Hadir', AppColors.success),
        ('Rab, 01 Mei', 'Hadir', AppColors.success),
      ];
    }
    return const [
      ('Sen, 13 Mei', 'Hadir', AppColors.success),
      ('Sen, 06 Mei', 'Hadir', AppColors.success),
      ('Sen, 29 Apr', 'Izin', AppColors.warning),
      ('Sen, 22 Apr', 'Hadir', AppColors.success),
    ];
  }
}

class _EvaluasiTab extends StatelessWidget {
  final ParentChildModel child;

  const _EvaluasiTab({required this.child});

  @override
  Widget build(BuildContext context) {
    final items = child.id == 'sinta'
        ? const [('Kata Dasar', 'Sangat Baik', 5), ('Kihon', 'Baik', 4), ('Disiplin', 'A', 5)]
        : child.id == 'rio'
            ? const [('Kumite', 'Cukup', 3), ('Kihon', 'Cukup', 3), ('Fisik', 'Baik', 4)]
            : const [('Kihon (Dasar)', 'Baik', 4), ('Kata Heian Shodan', 'Cukup', 3), ('Kumite Dasar', 'Baik', 4)];

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final (skill, label, stars) = items[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(skill, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(
                  5,
                  (s) => Icon(
                    LucideIcons.star,
                    size: 14,
                    color: s < stars ? const Color(0xFFE67E22) : AppColors.textLight,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text('Evaluasi terakhir · ${child.coach}', style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
            ],
          ),
        );
      },
    );
  }
}
