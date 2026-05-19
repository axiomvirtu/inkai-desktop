import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/schedule_event.dart';
import '../providers/schedule_provider.dart';
import '../widgets/schedule_form.dart';
import '../widgets/schedule_agenda_sheet.dart';
import '../widgets/schedule_attendance_section.dart';
import '../widgets/schedule_countdown_banner.dart';
import '../widgets/schedule_activity_card.dart';
import '../widgets/schedule_month_calendar.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  ScheduleEventType? _filterType;
  String _filterLabel = 'Semua';

  static const _filters = ['Semua', 'Latihan', 'Ujian', 'Kejuaraan'];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
    ScheduleProvider.instance.addListener(_onProviderChanged);
    ScheduleProvider.instance.fetchEvents();
  }

  @override
  void dispose() {
    ScheduleProvider.instance.removeListener(_onProviderChanged);
    super.dispose();
  }

  void _onProviderChanged() {
    if (mounted) setState(() {});
  }

  ScheduleEventType? _typeFromLabel(String label) {
    switch (label) {
      case 'Latihan': return ScheduleEventType.latihan;
      case 'Ujian': return ScheduleEventType.ujian;
      case 'Kejuaraan': return ScheduleEventType.event;
      default: return null;
    }
  }

  void _onDaySelected(DateTime date) {
    setState(() => _selectedDate = date);
    final dayEvents = ScheduleProvider.instance.forDay(date, type: _filterType);
    if (dayEvents.isNotEmpty) {
      showScheduleAgendaSheet(context, date, dayEvents);
    }
  }

  List<ScheduleEvent> get _visibleEvents {
    final provider = ScheduleProvider.instance;
    final dayEvents = provider.forDay(_selectedDate, type: _filterType);
    if (dayEvents.isNotEmpty) return dayEvents;
    return provider
        .filtered(type: _filterType)
        .where((e) => e.startDateTime.isAfter(DateTime.now()) || e.occursOn(_selectedDate))
        .toList();
  }

  void _onAdd() {
    showDialog(
      context: context,
      builder: (_) => ScheduleForm(onSave: (event) => ScheduleProvider.instance.addEvent(event)),
    );
  }

  void _onEdit(ScheduleEvent event) {
    showDialog(
      context: context,
      builder: (_) => ScheduleForm(
        event: event,
        onSave: (updated) => ScheduleProvider.instance.updateEvent(updated),
      ),
    );
  }

  void _onDelete(ScheduleEvent event) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Jadwal'),
        content: Text('Apakah Anda yakin ingin menghapus "${event.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              ScheduleProvider.instance.deleteEvent(event);
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = ScheduleProvider.instance;
    final nextEvent = provider.nextUpcoming;
    final visibleEvents = _visibleEvents;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Jadwal & Absensi',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          // Tombol Tambah Jadwal
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              onPressed: _onAdd,
              icon: const Icon(LucideIcons.plus, size: 14, color: Colors.white),
              label: const Text(
                'Tambah Jadwal',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
            ),
          ),
          // Tombol kembali ke bulan ini
          IconButton(
            onPressed: () {
              final now = DateTime.now();
              setState(() {
                _focusedMonth = DateTime(now.year, now.month);
                _selectedDate = DateTime(now.year, now.month, now.day);
              });
            },
            icon: const Icon(LucideIcons.calendarDays, color: AppColors.textPrimary),
            tooltip: 'Ke bulan berjalan',
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Countdown banner
          if (nextEvent != null)
            SliverToBoxAdapter(child: ScheduleCountdownBanner(event: nextEvent)),

          // Kalender bulan
          SliverToBoxAdapter(
            child: ScheduleMonthCalendar(
              focusedMonth: _focusedMonth,
              selectedDate: _selectedDate,
              eventDays: (day) => provider.hasEventOnDay(day, type: _filterType),
              onPreviousMonth: () => setState(() {
                _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
              }),
              onNextMonth: () => setState(() {
                _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
              }),
              onDaySelected: _onDaySelected,
            ),
          ),

          // Hint tap
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  Icon(Icons.star_rounded, size: 12, color: AppColors.primary.withValues(alpha: 0.8)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Ketuk tanggal berbintang untuk melihat agenda kegiatan',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary.withValues(alpha: 0.9)),
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Absensi section
          SliverToBoxAdapter(
            child: ScheduleAttendanceSection(
              selectedDate: _selectedDate,
              focusedMonth: _focusedMonth,
            ),
          ),

          // Section header: Jadwal & Kegiatan
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Jadwal & Kegiatan',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _onAdd,
                    icon: const Icon(LucideIcons.plus, size: 14),
                    label: const Text('Tambah', style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),

          // Filter chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((label) {
                    final selected = _filterLabel == label;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: FilterChip(
                        label: Text(label),
                        selected: selected,
                        onSelected: (_) => setState(() {
                          _filterLabel = label;
                          _filterType = _typeFromLabel(label);
                        }),
                        backgroundColor: Colors.white,
                        selectedColor: AppColors.primary.withValues(alpha: 0.1),
                        checkmarkColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selected ? AppColors.primary : AppColors.textSecondary,
                          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          // Events list atau empty state
          if (visibleEvents.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(LucideIcons.calendarX2, size: 48, color: AppColors.textLight),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada jadwal',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap tombol "Tambah Jadwal" untuk menambahkan kegiatan baru.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppColors.textLight),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _onAdd,
                        icon: const Icon(LucideIcons.plus, size: 14),
                        label: const Text('Tambah Jadwal'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final event = visibleEvents[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: index < visibleEvents.length - 1 ? 12 : 0),
                      child: Stack(
                        children: [
                          InkWell(
                            onTap: () => showScheduleAgendaSheet(context, event.date, [event]),
                            borderRadius: BorderRadius.circular(14),
                            child: ScheduleActivityCard(event: event),
                          ),
                          // Edit & Delete action buttons
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Row(
                              children: [
                                _actionBtn(LucideIcons.pencil, onTap: () => _onEdit(event)),
                                const SizedBox(width: 4),
                                _actionBtn(LucideIcons.trash2, color: AppColors.error, onTap: () => _onDelete(event)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: visibleEvents.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _actionBtn(IconData icon, {Color? color, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)],
        ),
        child: Icon(icon, size: 13, color: color ?? AppColors.textSecondary),
      ),
    );
  }
}
