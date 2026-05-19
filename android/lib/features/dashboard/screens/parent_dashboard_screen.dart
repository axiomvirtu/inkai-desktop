import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../data/parent_children_mock.dart';
import '../models/parent_child_model.dart';
import '../widgets/parent_child_switcher.dart';
import '../widgets/parent_children_scope.dart';
import '../widgets/parent_top_bar.dart';

/// Portal orang tua — layout desktop (di dalam MainNavigationShell).
class ParentDashboardScreen extends StatelessWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = ParentChildrenScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const ParentTopBar(),
          Expanded(
            child: ListenableBuilder(
              listenable: notifier,
              builder: (context, _) {
                if (!notifier.hasChildren) {
                  return const ParentNoChildrenPlaceholder(
                    subtitle:
                        'Hubungi pengurus dojo untuk menghubungkan akun dengan data anak Anda.',
                  );
                }
                final child = notifier.selected!;
                final announcements = ParentChildrenMock.announcementsFor(child);
                final schedules = ParentChildrenMock.scheduleFor(child);

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ParentPageHeader(
                        title: 'Dashboard Anak',
                        subtitlePrefix: 'Ringkasan perkembangan',
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, c) {
                          if (c.maxWidth > 900) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(width: 360, child: _childProfileCard(child)),
                                const SizedBox(width: 16),
                                Expanded(child: _statsRow(child)),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              _childProfileCard(child),
                              const SizedBox(height: 12),
                              _statsRow(child),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, c) {
                          if (c.maxWidth > 900) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _announcementsSection(announcements)),
                                const SizedBox(width: 16),
                                Expanded(child: _upcomingSection(schedules)),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              _announcementsSection(announcements),
                              const SizedBox(height: 12),
                              _upcomingSection(schedules),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _childProfileCard(ParentChildModel child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(radius: 36, backgroundImage: NetworkImage(child.avatarUrl)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(child.dojo, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Icon(Icons.circle, color: child.beltColor, size: 10),
                        Text(
                          child.beltLabel,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(child.memberStatus, style: const TextStyle(color: Colors.white, fontSize: 10)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Pelatih: ${child.coach}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70),
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: const Text('Profil Lengkap', style: TextStyle(fontSize: 11)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsRow(ParentChildModel child) {
    return Row(
      children: [
        Expanded(child: _statCard('Kehadiran', child.attendanceLabel, 'Latihan bulan ini', LucideIcons.calendarCheck, const Color(0xFF27AE60))),
        const SizedBox(width: 10),
        Expanded(child: _statCard('Pembayaran', child.paymentStatus, child.paymentPeriod, LucideIcons.wallet, const Color(0xFF2980B9))),
        const SizedBox(width: 10),
        Expanded(child: _statCard('Event', '${child.upcomingEvents}', 'Mendatang', LucideIcons.trophy, const Color(0xFFE67E22))),
        const SizedBox(width: 10),
        Expanded(child: _statCard('Ujian', '${child.upcomingExams}', 'Mendatang', LucideIcons.award, const Color(0xFF8E44AD))),
      ],
    );
  }

  Widget _statCard(String title, String value, String sub, IconData icon, Color color) {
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
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            sub,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: const TextStyle(fontSize: 10, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _announcementsSection(List<ParentAnnouncementItem> items) {
    return _panel(
      title: 'Pengumuman Terbaru',
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _announcement(
              items[i].title,
              items[i].subtitle,
              i == 0 ? LucideIcons.megaphone : LucideIcons.award,
              i == 0 ? const Color(0xFFFFEBEE) : const Color(0xFFE3F2FD),
              i == 0 ? AppColors.error : const Color(0xFF2980B9),
            ),
          ],
        ],
      ),
    );
  }

  Widget _upcomingSection(List<ParentScheduleItem> items) {
    return _panel(
      title: 'Jadwal Mendatang',
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 16),
            _scheduleRow(items[i].title, items[i].displayTime, i == 0 ? LucideIcons.calendar : LucideIcons.award),
          ],
        ],
      ),
    );
  }

  Widget _panel({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              TextButton(onPressed: () {}, child: const Text('Lihat Semua', style: TextStyle(fontSize: 11))),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _announcement(String title, String date, IconData icon, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 18, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(date, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textLight),
        ],
      ),
    );
  }

  Widget _scheduleRow(String title, String time, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
