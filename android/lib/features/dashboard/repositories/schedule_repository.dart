import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/config/api_config.dart';
import '../models/schedule_event.dart';

class ScheduleRepository {
  final List<ScheduleEvent> _events = [];

  List<ScheduleEvent> get cached => List.unmodifiable(_events);

  ScheduleEventType _parseType(String? t) {
    switch (t) {
      case 'ujian':
        return ScheduleEventType.ujian;
      case 'event':
        return ScheduleEventType.event;
      default:
        return ScheduleEventType.latihan;
    }
  }

  String _typeToApi(ScheduleEventType t) {
    switch (t) {
      case ScheduleEventType.ujian:
        return 'ujian';
      case ScheduleEventType.event:
        return 'event';
      case ScheduleEventType.latihan:
        return 'latihan';
    }
  }

  AttendanceStatus? _parseAttendance(String? a) {
    switch (a) {
      case 'hadir':
        return AttendanceStatus.hadir;
      case 'izin':
        return AttendanceStatus.izin;
      case 'alpha':
        return AttendanceStatus.alpha;
      case 'belum':
        return AttendanceStatus.belum;
      default:
        return null;
    }
  }

  ScheduleEvent _fromRow(Map<String, dynamic> e) {
    final start = DateTime.tryParse(e['start_datetime']?.toString() ?? '') ?? DateTime.now();
    final endStr = e['end_datetime']?.toString();
    final type = _parseType(e['event_type']?.toString());
    final iconColor = Color(e['icon_color'] as int? ?? ScheduleEvent.colorForType(type).toARGB32());
    return ScheduleEvent(
      id: e['id']?.toString(),
      date: DateTime(start.year, start.month, start.day),
      endDate: endStr != null ? DateTime.tryParse(endStr) : null,
      startDateTime: start,
      title: e['title'].toString(),
      location: e['location']?.toString() ?? '',
      timeLabel: e['time_label']?.toString() ?? '',
      status: e['status']?.toString() ?? 'Mendatang',
      type: type,
      icon: ScheduleEvent.iconForType(type),
      statusColor: iconColor,
      attendance: _parseAttendance(e['attendance']?.toString()),
    );
  }

  Map<String, dynamic> _toBody(ScheduleEvent e, String id) => {
    'id': id,
    'title': e.title,
    'location': e.location,
    'time_label': e.timeLabel,
    'status': e.status,
    'event_type': _typeToApi(e.type),
    'start_datetime': e.startDateTime.toIso8601String(),
    'end_datetime': e.endDate?.toIso8601String(),
    'date_key': '${e.date.year}-${e.date.month}-${e.date.day}',
    'attendance': e.attendance?.name,
    'icon_color': e.statusColor.toARGB32(),
  };

  Future<List<ScheduleEvent>> fetchAll() async {
    final rows = await ApiClient.getList(ApiConfig.schedules);
    _events.clear();
    for (final e in rows) {
      _events.add(_fromRow(e));
    }
    _events.sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    return cached;
  }

  Future<void> add(ScheduleEvent event) async {
    final id = 'sch-${DateTime.now().millisecondsSinceEpoch}';
    final res = await ApiClient.post(ApiConfig.schedules, _toBody(event, id));
    if (res != null) {
      await fetchAll();
    } else {
      _events.add(event);
      _events.sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
    }
  }

  Future<void> update(ScheduleEvent event, String id) async {
    await ApiClient.put('${ApiConfig.schedules}/$id', _toBody(event, id));
    await fetchAll();
  }

  Future<void> delete(String id) async {
    await ApiClient.delete('${ApiConfig.schedules}/$id');
    await fetchAll();
  }
}
