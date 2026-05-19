import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/navigation/dashboard_navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../data/payment_store.dart';
import '../models/championship_model.dart';
import '../models/payment_model.dart';
import '../widgets/event_kejuaraan_top_bar.dart';
import '../providers/championship_provider.dart';
import '../widgets/event_kejuaraan_form.dart';

class EventKejuaraanScreen extends StatefulWidget {
  const EventKejuaraanScreen({super.key});

  @override
  State<EventKejuaraanScreen> createState() => _EventKejuaraanScreenState();
}

class _EventKejuaraanScreenState extends State<EventKejuaraanScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  ChampionshipEvent? _selectedEvent;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final provider = ChampionshipProvider.instance;
    provider.addListener(_onProviderChange);
    provider.fetchEvents().then((_) {
      if (!mounted) return;
      if (provider.events.isNotEmpty) {
        setState(() => _selectedEvent = provider.events.first);
      }
      PaymentStore.instance.syncFromChampionships(provider.events);
    });
  }

  void _onProviderChange() {
    if (mounted) setState(() {});
    PaymentStore.instance.syncFromChampionships(ChampionshipProvider.instance.events);
  }

  @override
  void dispose() {
    _tabController.dispose();
    ChampionshipProvider.instance.removeListener(_onProviderChange);
    super.dispose();
  }

  List<ChampionshipEvent> get _events => ChampionshipProvider.instance.events;

  int get _totalTerdaftar =>
      _events.fold(0, (sum, e) => sum + e.terdaftarCount);

  int get _totalMedali => _events.fold(
        0,
        (sum, e) =>
            sum +
            e.results.where((r) => r.medali != '-').length,
      );

  void _onAdd() {
    showDialog(
      context: context,
      builder: (_) => EventKejuaraanForm(
        onSave: (event) {
          ChampionshipProvider.instance.addEvent(event);
        },
      ),
    );
  }

  void _onEdit(ChampionshipEvent event) {
    showDialog(
      context: context,
      builder: (_) => EventKejuaraanForm(
        event: event,
        onSave: (updated) {
          ChampionshipProvider.instance.updateEvent(updated);
          if (_selectedEvent?.id == updated.id) {
            setState(() => _selectedEvent = updated);
          }
        },
      ),
    );
  }

  void _onDelete(ChampionshipEvent event) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Event'),
        content: Text('Apakah Anda yakin ingin menghapus "${event.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              ChampionshipProvider.instance.deleteEvent(event.id);
              if (_selectedEvent?.id == event.id) {
                setState(() => _selectedEvent = null);
              }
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const EventKejuaraanTopBar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPageHeader(),
                  const SizedBox(height: 10),
                  _buildStatsRow(),
                  const SizedBox(height: 10),
                  _buildTabBar(),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildEventListTab(),
                        _buildPendaftaranTab(),
                        _buildHasilTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Event / Kejuaraan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.1,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Dashboard  ›  Aktivitas  ›  Event / Kejuaraan',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(LucideIcons.download, size: 14),
          label: const Text('Export', style: TextStyle(fontSize: 12)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: _onAdd,
          icon: const Icon(LucideIcons.plus, size: 14, color: Colors.white),
          label: const Text(
            'Buat Event',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 32),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    final aktif = _events
        .where((e) =>
            e.status == 'Pendaftaran Dibuka' || e.status == 'Berlangsung')
        .length;
    return SizedBox(
      height: 68,
      child: Row(
        children: [
          _statCard(
            'Total Event',
            '${_events.length}',
            'Semua periode',
            LucideIcons.trophy,
            const Color(0xFFC62828),
            const Color(0xFFFFEBEE),
          ),
          const SizedBox(width: 10),
          _statCard(
            'Event Aktif',
            '$aktif',
            'Pendaftaran / berjalan',
            LucideIcons.zap,
            const Color(0xFF2980B9),
            const Color(0xFFE3F2FD),
          ),
          const SizedBox(width: 10),
          _statCard(
            'Atlet Terdaftar',
            '$_totalTerdaftar',
            'Status terdaftar',
            LucideIcons.users,
            const Color(0xFF27AE60),
            const Color(0xFFE8F8F0),
          ),
          const SizedBox(width: 10),
          _statCard(
            'Total Medali',
            '$_totalMedali',
            'Emas, perak, perunggu',
            LucideIcons.medal,
            const Color(0xFFF1C40F),
            const Color(0xFFFFFDE7),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
    Color iconColor,
    Color iconBg,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        tabs: const [
          Tab(text: 'Daftar Event'),
          Tab(text: 'Pendaftaran Atlet'),
          Tab(text: 'Hasil Kejuaraan'),
        ],
      ),
    );
  }

  Widget _buildEventListTab() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 5, child: _buildEventSidebar()),
        const SizedBox(width: 10),
        Expanded(
          flex: 7,
          child: _selectedEvent == null
              ? _emptyState('Pilih event untuk melihat detail')
              : _buildEventDetail(_selectedEvent!),
        ),
      ],
    );
  }

  Widget _buildEventSidebar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Text(
              'Event & Kejuaraan',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: _events.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final event = _events[i];
                final selected = _selectedEvent?.id == event.id;
                return InkWell(
                  onTap: () => setState(() => _selectedEvent = event),
                  child: Container(
                    color: selected
                        ? const Color(0xFFFFF5F5)
                        : (i.isOdd ? const Color(0xFFFAFAFA) : Colors.white),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            LucideIcons.trophy,
                            size: 18,
                            color: Color(0xFFF39C12),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                event.dateRange,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _eventStatusChip(event.status),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventDetail(ChampionshipEvent event) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.all(14),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        event.id,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
                _eventStatusChip(event.status),
                const SizedBox(width: 8),
                _actionBtn(LucideIcons.pencil, onTap: () => _onEdit(event)),
                const SizedBox(width: 4),
                _actionBtn(LucideIcons.trash2, color: AppColors.error, onTap: () => _onDelete(event)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              event.deskripsi,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _infoItem(LucideIcons.mapPin, event.venue),
                _infoItem(LucideIcons.calendar, event.dateRange),
                _infoItem(
                  LucideIcons.clock,
                  'Batas daftar: ${event.registrationDeadline}',
                ),
                _infoItem(LucideIcons.wallet, event.biayaPendaftaran),
                _infoItem(LucideIcons.phone, event.kontakPanitia),
              ],
            ),
            const SizedBox(height: 10),
            _paymentBanner(event),
            const SizedBox(height: 14),
            Row(
              children: [
                _miniStat('Terdaftar', '${event.terdaftarCount}'),
                const SizedBox(width: 8),
                _miniStat('Pendaftaran', '${event.registrations.length}'),
                const SizedBox(width: 8),
                _miniStat('Hasil', '${event.results.length}'),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Atlet yang Mengikuti Event Ini',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (event.registrations.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Belum ada atlet terdaftar',
                  style: TextStyle(fontSize: 11, color: AppColors.textLight),
                ),
              )
            else
              ...event.registrations.map(_registrationTile),
          ],
        ),
      ),
    );
  }

  Widget _buildPendaftaranTab() {
    final event = _selectedEvent ?? (_events.isNotEmpty ? _events.first : null);
    if (event == null) return _emptyState('Belum ada data event');
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kelola Pendaftaran',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Admin/pengurus dapat mengubah info pendaftaran event',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _eventDropdown(),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _onEdit(event),
                  icon: const Icon(LucideIcons.settings, size: 14),
                  label: const Text(
                    'Edit Info Event',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(LucideIcons.userPlus, size: 14),
                  label: const Text(
                    'Daftarkan Atlet',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 32),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
          _infoPendaftaranBanner(event),
          const Divider(height: 1),
          _tableHeader(const [
            'Atlet',
            'Dojo',
            'Kategori',
            'Kelas',
            'Status',
            'Aksi',
          ]),
          Expanded(
            child: event.registrations.isEmpty
                ? _emptyState('Belum ada pendaftaran untuk event ini')
                : ListView.builder(
                    itemCount: event.registrations.length,
                    itemBuilder: (context, i) {
                      final reg = event.registrations[i];
                      return _registrationRow(reg, i.isOdd, event);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _infoPendaftaranBanner(ChampionshipEvent event) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: event.pendaftaranDibuka
            ? const Color(0xFFE8F8F0)
            : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: event.pendaftaranDibuka
              ? const Color(0xFF27AE60).withValues(alpha: 0.3)
              : const Color(0xFFF39C12).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            event.pendaftaranDibuka
                ? LucideIcons.checkCircle2
                : LucideIcons.lock,
            size: 16,
            color: event.pendaftaranDibuka
                ? const Color(0xFF27AE60)
                : const Color(0xFFF39C12),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.pendaftaranDibuka
                      ? 'Pendaftaran Dibuka'
                      : 'Pendaftaran Ditutup',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Biaya: ${event.biayaPendaftaran} · Batas: ${event.registrationDeadline}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _onEdit(event),
            child: const Text('Ubah', style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildHasilTab() {
    final event = _selectedEvent ?? (_events.isNotEmpty ? _events.first : null);
    if (event == null) return _emptyState('Belum ada data event');
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Hasil Kejuaraan per Event',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _eventDropdown(),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(LucideIcons.plus, size: 14),
                  label: const Text(
                    'Input Hasil',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 32),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _tableHeader(const [
            'Atlet',
            'Dojo',
            'Kategori',
            'Kelas',
            'Peringkat',
            'Medali',
          ]),
          Expanded(
            child: event.results.isEmpty
                ? _emptyState(
                    event.status == 'Selesai'
                        ? 'Belum ada hasil diinput untuk event ini'
                        : 'Hasil akan tersedia setelah event selesai',
                  )
                : ListView.builder(
                    itemCount: event.results.length,
                    itemBuilder: (context, i) {
                      final r = event.results[i];
                      return Container(
                        color:
                            i.isOdd ? const Color(0xFFFAFAFA) : Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.athleteName,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    r.athleteId,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(r.dojo, style: _cellStyle),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(r.kategori, style: _cellStyle),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(r.kelas, style: _cellStyle),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(r.peringkat, style: _cellStyle),
                            ),
                            Expanded(
                              flex: 2,
                              child: _medaliBadge(r.medali, r.medaliColor),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _registrationRow(
    ChampionshipRegistration reg,
    bool alternate,
    ChampionshipEvent event,
  ) {
    return Container(
      color: alternate ? const Color(0xFFFAFAFA) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reg.athleteName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  reg.athleteId,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text(reg.dojo, style: _cellStyle)),
          Expanded(flex: 2, child: Text(reg.kategori, style: _cellStyle)),
          Expanded(flex: 2, child: Text(reg.kelas, style: _cellStyle)),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: reg.statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                reg.status,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: reg.statusColor,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => DashboardNavigation.goToKejuaraanPayment(
                    event.id,
                    athleteId: reg.athleteId,
                  ),
                  icon: const Icon(LucideIcons.wallet, size: 14),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Lihat tagihan',
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: () => _showEditRegistrationDialog(reg, event),
                  icon: const Icon(LucideIcons.pencil, size: 14),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Edit pendaftaran',
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    LucideIcons.trash2,
                    size: 14,
                    color: AppColors.error,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Hapus',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _registrationTile(ChampionshipRegistration reg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reg.athleteName,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${reg.kategori} · ${reg.kelas}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            reg.status,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: reg.statusColor,
            ),
          ),
        ],
      ),
    );
  }



  void _showEditRegistrationDialog(
    ChampionshipRegistration reg,
    ChampionshipEvent event,
  ) {
    final kategoriCtrl = TextEditingController(text: reg.kategori);
    final kelasCtrl = TextEditingController(text: reg.kelas);
    var status = reg.status;
    const statuses = [
      'Terdaftar',
      'Menunggu Pembayaran',
      'Dibatalkan',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text(
            'Edit Pendaftaran Atlet',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reg.athleteName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  reg.dojo,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                _dialogField('Kategori', kategoriCtrl),
                const SizedBox(height: 10),
                _dialogField('Kelas / Divisi', kelasCtrl),
                const SizedBox(height: 10),
                const Text(
                  'Status Pendaftaran',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: statuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => status = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final updatedReg = ChampionshipRegistration(
                  id: reg.id,
                  athleteId: reg.athleteId,
                  athleteName: reg.athleteName,
                  dojo: reg.dojo,
                  kategori: kategoriCtrl.text,
                  kelas: kelasCtrl.text,
                  status: status,
                  tanggalDaftar: reg.tanggalDaftar,
                );
                
                ChampionshipProvider.instance.updateRegistration(event.id, updatedReg);
                
                // Get the updated event for PaymentStore
                final updatedEvent = ChampionshipProvider.instance.events.firstWhere((e) => e.id == event.id);
                if (_selectedEvent?.id == event.id) {
                  setState(() => _selectedEvent = updatedEvent);
                }
                
                PaymentStore.instance.upsertRegistrationBill(
                  updatedEvent,
                  updatedReg,
                );
                
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Pendaftaran ${reg.athleteName} diperbarui'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 12),
          decoration: InputDecoration(
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _eventDropdown() {
    final event = _selectedEvent ?? (_events.isNotEmpty ? _events.first : null);
    if (event == null) return const SizedBox.shrink();
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: event.id,
          isDense: true,
          style: const TextStyle(fontSize: 11),
          items: _events
              .map(
                (e) => DropdownMenuItem(
                  value: e.id,
                  child: Text(e.name, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (id) {
            if (id == null) return;
            setState(() {
              _selectedEvent = _events.firstWhere((e) => e.id == id);
            });
          },
        ),
      ),
    );
  }

  Widget _paymentBanner(ChampionshipEvent event) {
    final bills = PaymentStore.instance.billsForEvent(event.id);
    final unpaid = bills.where((b) => b.status.canPay).length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF39C12).withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.wallet, size: 16, color: Color(0xFFF39C12)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tagihan Kejuaraan',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  bills.isEmpty
                      ? 'Belum ada tagihan pendaftaran'
                      : '${bills.length} tagihan · $unpaid belum lunas · ${event.biayaPendaftaran}/atlet',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () =>
                DashboardNavigation.goToKejuaraanPayment(event.id),
            icon: const Icon(LucideIcons.arrowRight, size: 14),
            label: const Text('Ke Pembayaran', style: TextStyle(fontSize: 11)),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _eventStatusChip(String status) {
    Color bg;
    Color fg;
    switch (status) {
      case 'Pendaftaran Dibuka':
        bg = const Color(0xFFE8F8F0);
        fg = const Color(0xFF27AE60);
        break;
      case 'Selesai':
        bg = const Color(0xFFF5F5F5);
        fg = AppColors.textSecondary;
        break;
      default:
        bg = const Color(0xFFE3F2FD);
        fg = const Color(0xFF2980B9);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }

  Widget _medaliBadge(String medali, Color color) {
    return Row(
      children: [
        Icon(LucideIcons.medal, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          medali,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _tableHeader(List<String> columns) {
    return Container(
      color: const Color(0xFFF9FAFB),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: columns
            .map(
              (c) => Expanded(
                flex: c == 'Atlet' ? 3 : 2,
                child: Text(
                  c,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _infoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textLight),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _miniStat(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.textLight),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.inbox, size: 40, color: AppColors.textLight),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  static const _cellStyle = TextStyle(fontSize: 11, color: AppColors.textPrimary);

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
