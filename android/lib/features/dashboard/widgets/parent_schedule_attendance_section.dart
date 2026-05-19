import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/parent_child_model.dart';
import '../models/schedule_event.dart';

class ParentScheduleAttendanceSection extends StatelessWidget {
  const ParentScheduleAttendanceSection({
    super.key,
    required this.child,
    required this.selectedDate,
    required this.latihanEvents,
  });

  final ParentChildModel child;
  final DateTime selectedDate;
  final List<ScheduleEvent> latihanEvents;

  @override
  Widget build(BuildContext context) {
    var hadir = 0, izin = 0, alpha = 0, belum = 0;
    for (final e in latihanEvents) {
      switch (e.attendance ?? AttendanceStatus.belum) {
        case AttendanceStatus.hadir:
          hadir++;
        case AttendanceStatus.izin:
          izin++;
        case AttendanceStatus.alpha:
          alpha++;
        case AttendanceStatus.belum:
          belum++;
      }
    }

    final dayLatihan = latihanEvents.where((e) => e.occursOn(selectedDate)).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.clipboardCheck, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Absensi · ${child.name}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _chip('Hadir', hadir, AppColors.success),
              const SizedBox(width: 8),
              _chip('Izin', izin, AppColors.warning),
              const SizedBox(width: 8),
              _chip('Alpha', alpha, AppColors.error),
              const SizedBox(width: 8),
              _chip('Belum', belum, AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: 16),
          if (dayLatihan.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Tidak ada jadwal latihan pada tanggal ini.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            )
          else
            ...dayLatihan.map((e) {
              final status = e.attendance ?? AttendanceStatus.belum;
              final color = ScheduleEvent.attendanceColor(status);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(e.timeLabel, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Text(
                      ScheduleEvent.attendanceLabel(status),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _chip(String label, int n, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text('$n', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            Text(label, style: TextStyle(fontSize: 9, color: color)),
          ],
        ),
      ),
    );
  }
}
