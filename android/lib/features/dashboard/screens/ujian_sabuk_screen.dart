import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/navigation/dashboard_navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../data/payment_store.dart';
import '../models/belt_exam_model.dart';
import '../models/payment_model.dart';
import '../widgets/ujian_sabuk_top_bar.dart';
import '../providers/belt_exam_provider.dart';
import '../widgets/ujian_sabuk_form.dart';

class UjianSabukScreen extends StatefulWidget {
  const UjianSabukScreen({super.key});

  @override
  State<UjianSabukScreen> createState() => _UjianSabukScreenState();
}

class _UjianSabukScreenState extends State<UjianSabukScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  BeltExamSession? _selectedSession;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final provider = BeltExamProvider.instance;
    provider.addListener(_onProviderChange);
    provider.fetchSessions().then((_) {
      if (!mounted) return;
      if (provider.sessions.isNotEmpty) {
        setState(() => _selectedSession = provider.sessions.first);
      }
      PaymentStore.instance.syncFromBeltExams(provider.sessions);
    });
  }

  void _onProviderChange() {
    if (mounted) setState(() {});
    PaymentStore.instance.syncFromBeltExams(BeltExamProvider.instance.sessions);
  }

  @override
  void dispose() {
    _tabController.dispose();
    BeltExamProvider.instance.removeListener(_onProviderChange);
    super.dispose();
  }

  List<BeltExamSession> get _sessions => BeltExamProvider.instance.sessions;

  int get _totalPeserta =>
      _sessions.fold(0, (sum, s) => sum + s.participants.length);

  int get _totalLulus => _sessions.fold(
        0,
        (sum, s) => sum + s.lulusCount,
      );

  int get _totalKenaikan2 => _sessions.fold(
        0,
        (sum, s) => sum + s.kenaikan2Count,
      );

  List<BeltExamParticipant> get _allDoublePromotion => _sessions
      .expand((s) => s.doublePromotionParticipants)
      .toList();

  void _onAdd() {
    showDialog(
      context: context,
      builder: (_) => UjianSabukForm(
        onSave: (session) {
          BeltExamProvider.instance.addSession(session);
        },
      ),
    );
  }

  void _onEdit(BeltExamSession session) {
    showDialog(
      context: context,
      builder: (_) => UjianSabukForm(
        session: session,
        onSave: (updated) {
          BeltExamProvider.instance.updateSession(updated);
          if (_selectedSession?.id == updated.id) {
            setState(() => _selectedSession = updated);
          }
        },
      ),
    );
  }

  void _onDelete(BeltExamSession session) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Sesi Ujian'),
        content: Text('Apakah Anda yakin ingin menghapus "${session.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              BeltExamProvider.instance.deleteSession(session.id);
              if (_selectedSession?.id == session.id) {
                setState(() => _selectedSession = null);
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
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const UjianSabukTopBar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  isMobile ? _buildPageHeaderMobile() : _buildPageHeader(),
                  const SizedBox(height: 10),
                  _buildStatsRow(),
                  const SizedBox(height: 10),
                  _buildTabBar(),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildSesiTab(),
                        _buildPesertaHasilTab(),
                        _buildKenaikan2Tab(),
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

  Widget _buildPageHeaderMobile() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ujian Sabuk',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.1,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Dashboard › Aktivitas › Ujian',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        ElevatedButton(
          onPressed: _onAdd,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 32),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Icon(LucideIcons.plus, size: 16, color: Colors.white),
        ),
      ],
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
                'Ujian Sabuk',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.1,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Dashboard  ›  Aktivitas  ›  Ujian Sabuk',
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
            'Jadwalkan Ujian',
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
    final isMobile = MediaQuery.of(context).size.width < 600;
    final cards = [
      _statCard(
        'Sesi Ujian',
        '${_sessions.length}',
        'Tahun 2025–2026',
        LucideIcons.calendar,
        const Color(0xFFC62828),
        const Color(0xFFFFEBEE),
        isMobile,
      ),
      _statCard(
        'Total Peserta',
        '$_totalPeserta',
        'Semua sesi',
        LucideIcons.users,
        const Color(0xFF2980B9),
        const Color(0xFFE3F2FD),
        isMobile,
      ),
      _statCard(
        'Lulus Ujian',
        '$_totalLulus',
        _totalPeserta > 0
            ? '${((_totalLulus / _totalPeserta) * 100).toStringAsFixed(0)}%'
            : '—',
        LucideIcons.checkCircle2,
        const Color(0xFF27AE60),
        const Color(0xFFE8F8F0),
        isMobile,
      ),
      _statCard(
        'Kenaikan 2 Tingkat',
        '$_totalKenaikan2',
        'Atlet istimewa',
        LucideIcons.trendingUp,
        const Color(0xFF8E44AD),
        const Color(0xFFF3E5F5),
        isMobile,
      ),
    ];

    if (isMobile) {
      return SizedBox(
        height: 68,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          itemCount: cards.length,
          separatorBuilder: (context, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) => cards[i],
        ),
      );
    }

    return SizedBox(
      height: 68,
      child: Row(
        children: cards,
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
    bool isMobile,
  ) {
    final cardContent = Container(
      width: isMobile ? 155 : null,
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
    );

    if (isMobile) {
      return cardContent;
    }
    return Expanded(child: cardContent);
  }

  Widget _buildTabBar() {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: isMobile,
        tabAlignment: isMobile ? TabAlignment.start : null,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        tabs: const [
          Tab(text: 'Sesi Ujian'),
          Tab(text: 'Peserta & Hasil'),
          Tab(text: 'Kenaikan 2 Tingkat'),
        ],
      ),
    );
  }

  Widget _buildSesiTab() {
    final isMobile = MediaQuery.of(context).size.width < 600;
    if (isMobile) {
      return _buildSessionListMobile();
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: _buildSessionList(),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 7,
          child: _selectedSession == null
              ? _emptyState('Pilih sesi ujian untuk melihat detail')
              : _buildSessionDetail(_selectedSession!),
        ),
      ],
    );
  }

  Widget _buildSessionListMobile() {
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
              'Daftar Sesi Ujian',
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
              padding: EdgeInsets.zero,
              itemCount: _sessions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final session = _sessions[i];
                return InkWell(
                  onTap: () => _showSessionDetailBottomSheet(session),
                  child: Container(
                    color: i.isOdd ? const Color(0xFFFAFAFA) : Colors.white,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            LucideIcons.award,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${session.dojo} · ${session.tanggal}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _statusChip(session.status),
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

  void _showSessionDetailBottomSheet(BeltExamSession session) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Stack(
                children: [
                  ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    session.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                _statusChip(session.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('ID: ${session.id}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                _infoItem(LucideIcons.home, session.dojo),
                                _infoItem(LucideIcons.calendar, session.tanggal),
                                _infoItem(LucideIcons.clock, session.waktu),
                                _infoItem(LucideIcons.userCheck, session.pelatih),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _paymentBanner(session),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _miniStat('Peserta', '${session.participants.length}'),
                          const SizedBox(width: 8),
                          _miniStat('Lulus', '${session.lulusCount}'),
                          const SizedBox(width: 8),
                          _miniStat('2 Tingkat', '${session.kenaikan2Count}'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Daftar Peserta Sesi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...session.participants.map((p) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.athleteName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${p.sabukAwal} → ${p.sabukTarget}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _resultBadge(p.result),
                            ],
                          ),
                        ),
                      )),
                      const SizedBox(height: 40),
                    ],
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSessionList() {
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
              'Daftar Sesi Ujian',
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
              padding: EdgeInsets.zero,
              itemCount: _sessions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final session = _sessions[i];
                final selected = _selectedSession?.id == session.id;
                return InkWell(
                  onTap: () => setState(() => _selectedSession = session),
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
                            color: const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            LucideIcons.award,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${session.dojo} · ${session.tanggal}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _statusChip(session.status),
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

  Widget _buildSessionDetail(BeltExamSession session) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.all(14),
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
                      session.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.id,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              _statusChip(session.status),
              const SizedBox(width: 8),
              _actionBtn(LucideIcons.pencil, onTap: () => _onEdit(session)),
              const SizedBox(width: 4),
              _actionBtn(LucideIcons.trash2, color: AppColors.error, onTap: () => _onDelete(session)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _infoItem(LucideIcons.home, session.dojo),
              _infoItem(LucideIcons.calendar, session.tanggal),
              _infoItem(LucideIcons.clock, session.waktu),
              _infoItem(LucideIcons.userCheck, session.pelatih),
              _infoItem(LucideIcons.wallet, session.biayaUjian),
            ],
          ),
          const SizedBox(height: 10),
          _paymentBanner(session),
          const SizedBox(height: 12),
          Row(
            children: [
              _miniStat('Peserta', '${session.participants.length}'),
              const SizedBox(width: 8),
              _miniStat('Lulus', '${session.lulusCount}'),
              const SizedBox(width: 8),
              _miniStat('2 Tingkat', '${session.kenaikan2Count}'),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Ringkasan Peserta',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _participantTable(session.participants)),
        ],
      ),
    );
  }

  Widget _buildPesertaHasilTab() {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final session = _selectedSession ?? (_sessions.isNotEmpty ? _sessions.first : null);
    if (session == null) return _emptyState('Belum ada data sesi ujian');

    if (isMobile) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Hasil Ujian',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                ),
                _filterDropdown(
                  value: session.title,
                  items: _sessions.map((s) => s.title).toList(),
                  onChanged: (title) {
                    if (title == null) return;
                    setState(() {
                      _selectedSession = _sessions.firstWhere((s) => s.title == title);
                    });
                  },
                ),
              ],
            ),
            const Divider(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: session.participants.length,
                itemBuilder: (context, i) {
                  final p = session.participants[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFE5E7EB))),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.athleteName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                                const SizedBox(height: 4),
                                Text('Dojo: ${p.dojo}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _beltChip(p.sabukAwal, p.sabukAwalColor),
                                    const SizedBox(width: 6),
                                    const Icon(LucideIcons.arrowRight, size: 10, color: Colors.grey),
                                    const SizedBox(width: 6),
                                    _beltChip(p.sabukTarget, p.sabukTargetColor),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _resultBadge(p.result),
                              if (p.nilaiTeknik != null) ...[
                                const SizedBox(height: 4),
                                Text('Nilai: ${p.nilaiTeknik}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                              ],
                            ],
                          ),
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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Data Peserta & Hasil Ujian',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                _filterDropdown(
                  value: session.title,
                  items: _sessions.map((s) => s.title).toList(),
                  onChanged: (title) {
                    if (title == null) return;
                    setState(() {
                      _selectedSession =
                          _sessions.firstWhere((s) => s.title == title);
                    });
                  },
                ),
                const SizedBox(width: 8),
                _filterDropdown(
                  value: 'Semua Hasil',
                  items: const [
                    'Semua Hasil',
                    'Lulus',
                    'Tidak Lulus',
                    'Menunggu',
                  ],
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _tableHeader(const [
            'Atlet',
            'Dojo',
            'Sabuk Awal',
            'Sabuk Target',
            'Nilai',
            'Hasil',
          ]),
          Expanded(
            child: ListView.builder(
              itemCount: session.participants.length,
              itemBuilder: (context, i) {
                final p = session.participants[i];
                return _participantRow(p, i.isOdd);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKenaikan2Tab() {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final list = _allDoublePromotion;

    if (isMobile) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.trendingUp, size: 18, color: Color(0xFF8E44AD)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Kenaikan 2 Tingkat',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF3E5F5), borderRadius: BorderRadius.circular(12)),
                  child: Text('${list.length} Atlet', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8E44AD))),
                ),
              ],
            ),
            const Divider(height: 16),
            if (list.isEmpty)
              Expanded(child: _emptyState('Belum ada data'))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = list[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFE5E7EB))),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(p.athleteName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                                ),
                                if (p.nilaiTeknik != null)
                                  Text('Nilai: ${p.nilaiTeknik}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8E44AD))),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('Dojo: ${p.dojo}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _beltChip(p.sabukAwal, p.sabukAwalColor),
                                const SizedBox(width: 8),
                                const Icon(LucideIcons.arrowRight, size: 12, color: Colors.grey),
                                const SizedBox(width: 8),
                                _beltChip(p.sabukTarget, p.sabukTargetColor),
                              ],
                            ),
                            if (p.catatan != null) ...[
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: const Color(0xFFFAFAFA), borderRadius: BorderRadius.circular(6)),
                                child: Text('Catatan: ${p.catatan}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                              ),
                            ],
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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    LucideIcons.trendingUp,
                    size: 18,
                    color: Color(0xFF8E44AD),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Atlet Kenaikan 2 Tingkat',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Atlet yang memperoleh kenaikan sabuk melewati 1 tingkat dalam satu sesi ujian',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E5F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                     '${list.length} atlet',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8E44AD),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (list.isEmpty)
            Expanded(child: _emptyState('Belum ada atlet kenaikan 2 tingkat'))
          else ...[
            _tableHeader(const [
              'Atlet',
              'Dojo',
              'Sabuk Awal',
              'Sabuk Baru',
              'Nilai',
              'Catatan',
            ]),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final p = list[i];
                  return Container(
                    color: i.isOdd ? const Color(0xFFFAFAFA) : Colors.white,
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
                                p.athleteName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                p.athleteId,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(flex: 2, child: Text(p.dojo, style: _cellStyle)),
                        Expanded(
                          flex: 2,
                          child: _beltChip(p.sabukAwal, p.sabukAwalColor),
                        ),
                        Expanded(
                          flex: 2,
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.arrowRight,
                                size: 12,
                                color: AppColors.textLight,
                              ),
                              const SizedBox(width: 4),
                              _beltChip(p.sabukTarget, p.sabukTargetColor),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(p.nilaiTeknik ?? '—', style: _cellStyle),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            p.catatan ?? '—',
                            style: _cellStyle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _participantTable(List<BeltExamParticipant> participants) {
    if (participants.isEmpty) {
      return _emptyState('Belum ada peserta terdaftar');
    }
    return Column(
      children: [
        _tableHeader(const [
          'Atlet',
          'Sabuk',
          'Hasil',
        ]),
        Expanded(
          child: ListView.builder(
            itemCount: participants.length,
            itemBuilder: (context, i) {
              final p = participants[i];
              return Container(
                color: i.isOdd ? const Color(0xFFFAFAFA) : Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(p.athleteName, style: _cellStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${p.sabukAwal} → ${p.sabukTarget}',
                        style: _cellStyle,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: _resultBadge(p.result),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _participantRow(BeltExamParticipant p, bool alternate) {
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
                  p.athleteName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  p.athleteId,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text(p.dojo, style: _cellStyle)),
          Expanded(flex: 2, child: _beltChip(p.sabukAwal, p.sabukAwalColor)),
          Expanded(flex: 2, child: _beltChip(p.sabukTarget, p.sabukTargetColor)),
          Expanded(
            flex: 1,
            child: Text(p.nilaiTeknik ?? '—', style: _cellStyle),
          ),
          Expanded(flex: 2, child: _resultBadge(p.result)),
        ],
      ),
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
                flex: c == 'Atlet' || c == 'Catatan' ? 3 : 2,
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

  Widget _paymentBanner(BeltExamSession session) {
    final bills = PaymentStore.instance.billsForExamSession(session.id);
    final unpaid =
        bills.where((b) => b.status.canPay).length;
    final total = bills.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF8E44AD).withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.wallet, size: 16, color: Color(0xFF8E44AD)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tagihan Ujian Sabuk',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  total == 0
                      ? 'Belum ada tagihan terhubung'
                      : '$total tagihan · $unpaid belum lunas · ${session.jatuhTempoPembayaran}',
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
                DashboardNavigation.goToUjianSabukPayment(session.id),
            icon: const Icon(LucideIcons.arrowRight, size: 14),
            label: const Text('Ke Pembayaran', style: TextStyle(fontSize: 11)),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    Color bg;
    Color fg;
    switch (status) {
      case 'Selesai':
        bg = const Color(0xFFE8F8F0);
        fg = const Color(0xFF27AE60);
        break;
      case 'Dijadwalkan':
        bg = const Color(0xFFE3F2FD);
        fg = const Color(0xFF2980B9);
        break;
      default:
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFE67E22);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  Widget _resultBadge(BeltExamResultStatus result) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: result.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        result.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: result.color,
        ),
      ),
    );
  }

  Widget _beltChip(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black12),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: _cellStyle),
      ],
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
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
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
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
