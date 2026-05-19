import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/parent_children_mock.dart';
import '../data/schedule_mock.dart';
import '../models/parent_child_model.dart';
import '../models/schedule_event.dart';
import '../widgets/parent_child_switcher.dart';
import '../widgets/parent_children_scope.dart';
import '../widgets/parent_schedule_attendance_section.dart';
import '../widgets/parent_top_bar.dart';
import '../widgets/schedule_agenda_sheet.dart';
import '../widgets/schedule_countdown_banner.dart';
import '../widgets/schedule_activity_card.dart';
import '../widgets/schedule_month_calendar.dart';

class ParentScheduleScreen extends StatefulWidget {
  const ParentScheduleScreen({super.key});

  @override
  State<ParentScheduleScreen> createState() => _ParentScheduleScreenState();
}

class _ParentScheduleScreenState extends State<ParentScheduleScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  ScheduleEventType? _filterType;
  String _filterLabel = 'Semua';

  static const _filters = ['Semua', 'Latihan', 'Ujian', 'Kejuaraan'];

  @override
  void initState() {
    super.initState();
    _focusedMonth = ScheduleMock.defaultMonth;
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  ScheduleEventType? _typeFromLabel(String label) {
    switch (label) {
      case 'Latihan':
        return ScheduleEventType.latihan;
      case 'Ujian':
        return ScheduleEventType.ujian;
      case 'Kejuaraan':
        return ScheduleEventType.event;
      default:
        return null;
    }
  }

  void _onDaySelected(BuildContext context, ParentChildModel child, DateTime date) {
    setState(() => _selectedDate = date);
    final dayEvents = ParentChildrenMock.eventsForDay(child, date, type: _filterType);
    if (dayEvents.isNotEmpty) {
      showScheduleAgendaSheet(context, date, dayEvents);
    }
  }

  List<ScheduleEvent> _visibleEvents(ParentChildModel child) {
    final day = ParentChildrenMock.eventsForDay(child, _selectedDate, type: _filterType);
    if (day.isNotEmpty) return day;
    return ParentChildrenMock.eventsFor(child)
        .where((e) => _filterType == null || e.type == _filterType)
        .toList();
  }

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
                    subtitle: 'Jadwal latihan akan tampil setelah anak terdaftar.',
                  );
                }
                final child = notifier.selected!;
                final allEvents = ParentChildrenMock.eventsFor(child);
                final latihan = allEvents.where((e) => e.isLatihan).toList();
                final nextEvent = ParentChildrenMock.nextUpcomingFor(child);
                final visible = _visibleEvents(child);

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: ParentPageHeader(
                          title: 'Jadwal & Absensi',
                          subtitlePrefix: 'Latihan, ujian, dan kejuaraan',
                        ),
                      ),
                    ),
                    if (nextEvent != null)
                      SliverToBoxAdapter(child: ScheduleCountdownBanner(event: nextEvent)),
                    SliverToBoxAdapter(
                      child: ScheduleMonthCalendar(
                        focusedMonth: _focusedMonth,
                        selectedDate: _selectedDate,
                        eventDays: (day) => ParentChildrenMock.hasEventOnDay(child, day, type: _filterType),
                        onPreviousMonth: () {
                          setState(() {
                            _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                          });
                        },
                        onNextMonth: () {
                          setState(() {
                            _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                          });
                        },
                        onDaySelected: (date) => _onDaySelected(context, child, date),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: Row(
                          children: [
                            Icon(Icons.star_rounded, size: 12, color: AppColors.primary.withValues(alpha: 0.8)),
                            const SizedBox(width: 4),
                            Text(
                              'Ketuk tanggal berbintang untuk melihat agenda',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary.withValues(alpha: 0.9)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: ParentScheduleAttendanceSection(
                        child: child,
                        selectedDate: _selectedDate,
                        latihanEvents: latihan,
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Text(
                          'Jadwal & Kegiatan',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _filters.map((label) {
                              final selected = _filterLabel == label;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(label, style: const TextStyle(fontSize: 11)),
                                  selected: selected,
                                  onSelected: (_) {
                                    setState(() {
                                      _filterLabel = label;
                                      _filterType = _typeFromLabel(label);
                                    });
                                  },
                                  backgroundColor: Colors.white,
                                  selectedColor: AppColors.primary.withValues(alpha: 0.1),
                                  checkmarkColor: AppColors.primary,
                                  labelStyle: TextStyle(
                                    color: selected ? AppColors.primary : AppColors.textSecondary,
                                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                      color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                    if (visible.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'Belum ada jadwal untuk filter ini.',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final event = visible[index];
                              return Padding(
                                padding: EdgeInsets.only(bottom: index < visible.length - 1 ? 12 : 0),
                                child: InkWell(
                                  onTap: () => showScheduleAgendaSheet(context, event.date, [event]),
                                  borderRadius: BorderRadius.circular(14),
                                  child: ScheduleActivityCard(event: event),
                                ),
                              );
                            },
                            childCount: visible.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
