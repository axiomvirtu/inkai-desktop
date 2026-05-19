import '../models/schedule_event.dart';

class ScheduleMock {
  ScheduleMock._();

  static DateTime get defaultMonth {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  static List<ScheduleEvent> get events => const [];

  static ScheduleEvent? get nextUpcoming {
    final now = DateTime.now();
    final upcoming = events.where((e) => e.startDateTime.isAfter(now)).toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  static List<ScheduleEvent> forDay(DateTime day, {ScheduleEventType? type}) {
    return events.where((e) {
      if (type != null && e.type != type) return false;
      return e.occursOn(day);
    }).toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
  }

  static List<ScheduleEvent> latihanForDay(DateTime day) =>
      forDay(day, type: ScheduleEventType.latihan);

  static List<ScheduleEvent> filtered({ScheduleEventType? type}) {
    final list = type == null
        ? List<ScheduleEvent>.from(events)
        : events.where((e) => e.type == type).toList();
    list.sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    return list;
  }

  static bool hasEventOnDay(DateTime day, {ScheduleEventType? type}) {
    return forDay(day, type: type).isNotEmpty;
  }

  static ({int hadir, int izin, int alpha, int belum}) attendanceSummaryForMonth(
    DateTime month,
  ) {
    var hadir = 0, izin = 0, alpha = 0, belum = 0;
    for (final e in events) {
      if (!e.isLatihan || e.attendance == null) continue;
      if (e.date.year != month.year || e.date.month != month.month) continue;
      switch (e.attendance!) {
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
    return (hadir: hadir, izin: izin, alpha: alpha, belum: belum);
  }
}
