import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../data/schedule_mock.dart';
import '../models/schedule_event.dart';

class ScheduleAttendanceSection extends StatelessWidget {
  const ScheduleAttendanceSection({
    super.key,
    required this.selectedDate,
    required this.focusedMonth,
  });

  final DateTime selectedDate;
  final DateTime focusedMonth;

  @override
  Widget build(BuildContext context) {
    final summary = ScheduleMock.attendanceSummaryForMonth(focusedMonth);
    final latihan = ScheduleMock.latihanForDay(selectedDate);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.clipboardCheck, size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Absensi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Ringkasan latihan bulan ${_monthLabel(focusedMonth.month)}',
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _summaryChip('Hadir', summary.hadir, AppColors.success),
              const SizedBox(width: 8),
              _summaryChip('Izin', summary.izin, AppColors.warning),
              const SizedBox(width: 8),
              _summaryChip('Alpha', summary.alpha, AppColors.error),
              const SizedBox(width: 8),
              _summaryChip('Belum', summary.belum, AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _selectedLabel(selectedDate),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          if (latihan.isEmpty)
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
            ...latihan.map(_attendanceTile),
        ],
      ),
    );
  }

  static String _monthLabel(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }

  static String _selectedLabel(DateTime d) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return 'Absensi ${days[d.weekday - 1]}, ${d.day} ${_monthLabel(d.month)} ${d.year}';
  }

  Widget _summaryChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
            Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _attendanceTile(ScheduleEvent event) {
    final status = event.attendance ?? AttendanceStatus.belum;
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(event.icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(event.timeLabel, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              ScheduleEvent.attendanceLabel(status),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
