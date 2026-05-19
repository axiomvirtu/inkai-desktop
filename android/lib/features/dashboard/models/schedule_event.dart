import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

enum ScheduleEventType { latihan, event, ujian }

enum AttendanceStatus { hadir, izin, alpha, belum }

class ScheduleEvent {
  final String? id;
  final DateTime date;
  final DateTime? endDate;
  final DateTime startDateTime;
  final String title;
  final String location;
  final String timeLabel;
  final String status;
  final ScheduleEventType type;
  final IconData icon;
  final Color statusColor;
  final AttendanceStatus? attendance;

  const ScheduleEvent({
    this.id,
    required this.date,
    this.endDate,
    required this.startDateTime,
    required this.title,
    required this.location,
    required this.timeLabel,
    required this.status,
    required this.type,
    required this.icon,
    required this.statusColor,
    this.attendance,
  });

  bool get isLatihan => type == ScheduleEventType.latihan;

  bool get isPast => startDateTime.isBefore(DateTime.now());

  String get typeLabel {
    switch (type) {
      case ScheduleEventType.latihan:
        return title.toLowerCase().contains('bersama') ? 'Latihan Bersama' : 'Latihan';
      case ScheduleEventType.ujian:
        return 'Ujian Sabuk';
      case ScheduleEventType.event:
        return 'Kejuaraan';
    }
  }

  bool occursOn(DateTime day) {
    final start = DateTime(date.year, date.month, date.day);
    final target = DateTime(day.year, day.month, day.day);
    if (endDate == null) return start == target;
    final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
    return !target.isBefore(start) && !target.isAfter(end);
  }

  static IconData iconForType(ScheduleEventType type) {
    switch (type) {
      case ScheduleEventType.latihan:
        return LucideIcons.dumbbell;
      case ScheduleEventType.event:
        return LucideIcons.trophy;
      case ScheduleEventType.ujian:
        return LucideIcons.award;
    }
  }

  static Color colorForType(ScheduleEventType type) {
    switch (type) {
      case ScheduleEventType.latihan:
        return const Color(0xFF2980B9);
      case ScheduleEventType.ujian:
        return const Color(0xFFE67E22);
      case ScheduleEventType.event:
        return const Color(0xFF8E44AD);
    }
  }

  static String attendanceLabel(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.hadir:
        return 'Hadir';
      case AttendanceStatus.izin:
        return 'Izin';
      case AttendanceStatus.alpha:
        return 'Alpha';
      case AttendanceStatus.belum:
        return 'Belum Absen';
    }
  }

  static Color attendanceColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.hadir:
        return const Color(0xFF27AE60);
      case AttendanceStatus.izin:
        return const Color(0xFFF39C12);
      case AttendanceStatus.alpha:
        return const Color(0xFFD63031);
      case AttendanceStatus.belum:
        return const Color(0xFF636E72);
    }
  }
}
