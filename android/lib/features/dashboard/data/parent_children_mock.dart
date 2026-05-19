import '../models/parent_child_model.dart';
import '../models/schedule_event.dart';

/// Sumber data anak untuk portal orang tua (kosong sampai terhubung ke backend).
class ParentChildrenMock {
  ParentChildrenMock._();

  static const children = <ParentChildModel>[];

  static const announcementsByChild =
      <String, List<ParentAnnouncementItem>>{};

  static const scheduleByChild = <String, List<ParentScheduleItem>>{};

  static List<ParentAnnouncementItem> announcementsFor(ParentChildModel child) =>
      announcementsByChild[child.id] ?? const [];

  static List<ParentScheduleItem> scheduleFor(ParentChildModel child) =>
      scheduleByChild[child.id] ?? const [];

  static List<ScheduleEvent> eventsFor(ParentChildModel child) =>
      scheduleFor(child).map((i) => i.toEvent(child.dojo)).toList();

  static ScheduleEvent? nextUpcomingFor(ParentChildModel child) {
    final now = DateTime.now();
    final upcoming = eventsFor(child)
        .where((e) => e.startDateTime.isAfter(now))
        .toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  static List<ScheduleEvent> eventsForDay(
    ParentChildModel child,
    DateTime day, {
    ScheduleEventType? type,
  }) {
    return eventsFor(child).where((e) {
      if (type != null && e.type != type) return false;
      return e.occursOn(day);
    }).toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
  }

  static bool hasEventOnDay(
    ParentChildModel child,
    DateTime day, {
    ScheduleEventType? type,
  }) =>
      eventsForDay(child, day, type: type).isNotEmpty;

  static List<({String title, String body, String time, bool unread})>
      notificationsFor(ParentChildModel child) => const [];
}
