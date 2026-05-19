import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/schedule_event.dart';

class ScheduleActivityCard extends StatelessWidget {
  const ScheduleActivityCard({super.key, required this.event});

  final ScheduleEvent event;

  @override
  Widget build(BuildContext context) {
    final typeColor = ScheduleEvent.colorForType(event.type);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(event.icon, color: typeColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    event.typeLabel,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: typeColor),
                  ),
                ),
                const SizedBox(height: 6),
                Text(event.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(event.location, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 4),
                Text(event.timeLabel, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                if (event.isLatihan && event.attendance != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Absensi: ${ScheduleEvent.attendanceLabel(event.attendance!)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: ScheduleEvent.attendanceColor(event.attendance!),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              event.status,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              textAlign: TextAlign.end,
              style: TextStyle(color: event.statusColor, fontWeight: FontWeight.bold, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
