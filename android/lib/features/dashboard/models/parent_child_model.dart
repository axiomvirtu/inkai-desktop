import 'package:flutter/material.dart';

import 'schedule_event.dart';

/// Profil anak yang terhubung ke akun orang tua/wali.
class ParentChildModel {
  final String id;
  final String name;
  final String dojo;
  final String beltLabel;
  final Color beltColor;
  final String coach;
  final String avatarUrl;
  final String memberStatus;

  final int attendancePresent;
  final int attendanceTotal;
  final String paymentStatus;
  final String paymentPeriod;
  final int upcomingEvents;
  final int upcomingExams;
  final int unreadNotifications;

  final double beltProgress;
  final String beltSince;
  final String nextBeltLabel;
  final String nextBeltTarget;
  final String attendancePercent;
  final String techniqueRating;
  final String disciplineGrade;

  final String activeBillTotal;
  final int pendingBills;

  const ParentChildModel({
    required this.id,
    required this.name,
    required this.dojo,
    required this.beltLabel,
    required this.beltColor,
    required this.coach,
    required this.avatarUrl,
    required this.memberStatus,
    required this.attendancePresent,
    required this.attendanceTotal,
    required this.paymentStatus,
    required this.paymentPeriod,
    required this.upcomingEvents,
    required this.upcomingExams,
    required this.unreadNotifications,
    required this.beltProgress,
    required this.beltSince,
    required this.nextBeltLabel,
    required this.nextBeltTarget,
    required this.attendancePercent,
    required this.techniqueRating,
    required this.disciplineGrade,
    required this.activeBillTotal,
    required this.pendingBills,
  });

  String get attendanceLabel => '$attendancePresent / $attendanceTotal';

  int get beltProgressPercent => (beltProgress * 100).round();
}

class ParentAnnouncementItem {
  final String title;
  final String subtitle;

  const ParentAnnouncementItem({required this.title, required this.subtitle});
}

class ParentScheduleItem {
  final String title;
  final String time;
  final DateTime date;
  final ScheduleEventType type;

  const ParentScheduleItem({
    required this.title,
    required this.time,
    required this.date,
    this.type = ScheduleEventType.latihan,
  });

  String get displayTime {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} · $time';
  }

  ScheduleEvent toEvent(String location, {String status = 'Mendatang', Color statusColor = const Color(0xFF636E72)}) {
    final parts = time.split(':');
    final hour = int.tryParse(parts.first) ?? 16;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return ScheduleEvent(
      date: date,
      startDateTime: DateTime(date.year, date.month, date.day, hour, minute),
      title: title,
      location: location,
      timeLabel: time,
      status: status,
      type: type,
      icon: ScheduleEvent.iconForType(type),
      statusColor: statusColor,
      attendance: type == ScheduleEventType.latihan ? AttendanceStatus.belum : null,
    );
  }
}
