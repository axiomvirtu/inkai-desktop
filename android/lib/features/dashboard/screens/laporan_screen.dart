import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/admin_page_shell.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _periode = 'Mei 2026';

  bool get _isPengurus => AppSession.role.isPengurus;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _isPengurus ? 2 : 4,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _isPengurus
        ? ['Ringkasan', 'Kehadiran']
        : ['Ringkasan', 'Kehadiran', 'Keuangan', 'Aktivitas'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AdminTopBar(searchHint: 'Cari jenis laporan, periode...'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminPageHeader(
                    title: 'Laporan',
                    breadcrumb: _isPengurus
                        ? 'Dashboard  ›  ${AppSession.dojoName ?? "Dojo"}  ›  Laporan'
                        : 'Dashboard  ›  Laporan & Analitik',
                    actions: [
                      adminPeriodeDropdown(
                        value: _periode,
                        onChanged: (v) => setState(() => _periode = v),
                      ),
                      adminExportButton(),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AdminStatsRow(cards: _statCards),
                  const SizedBox(height: 10),
                  AdminPillTabBar(controller: _tabController, tabs: tabs),
                  const SizedBox(height: 10),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: _isPengurus
                          ? [_ringkasanTab(), _chartTab(
                              'Tren Kehadiran',
                              'Rata-rata kehadiran ${AppSession.dojoName ?? "dojo"} — $_periode',
                              LucideIcons.barChart3,
                            )]
                          : [
                              _ringkasanTab(),
                              _chartTab(
                                'Tren Kehadiran',
                                'Rata-rata kehadiran seluruh cabang — $_periode',
                                LucideIcons.barChart3,
                              ),
                              _chartTab(
                                'Arus Kas & Iuran',
                                'Pemasukan vs target — $_periode',
                                LucideIcons.lineChart,
                              ),
                              _chartTab(
                                'Aktivitas Dojo',
                                'Ujian, event, dan seminar — $_periode',
                                LucideIcons.activity,
                              ),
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

  List<AdminStatCard> get _statCards => [
        AdminStatCard(
          label: 'Laporan Tersedia',
          value: '0',
          subtitle: 'Jenis laporan aktif',
          icon: LucideIcons.fileSpreadsheet,
          accent: AppColors.primary,
          bg: const Color(0xFFFFEBEE),
        ),
        AdminStatCard(
          label: 'Diekspor Bulan Ini',
          value: '0',
          subtitle: 'PDF & Excel',
          icon: LucideIcons.download,
          accent: AppColors.info,
          bg: const Color(0xFFE8F4FD),
        ),
        AdminStatCard(
          label: 'Terjadwal Otomatis',
          value: '0',
          subtitle: 'Kirim mingguan',
          icon: LucideIcons.clock,
          accent: AppColors.success,
          bg: const Color(0xFFE8F8F0),
        ),
      ];

  Widget _ringkasanTab() {
    final reports = _isPengurus ? _pengurusReports : _adminReports;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AdminSectionCard(
          title: 'Jenis Laporan',
          child: LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 10) / 2;
              final cardW = w.clamp(160.0, 240.0);
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: reports
                    .map((r) => SizedBox(width: cardW, child: _reportCard(r)))
                    .toList(),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        AdminSectionCard(
          title: 'Laporan Terbaru',
          padding: EdgeInsets.zero,
          child: _recentTable(),
        ),
      ],
    );
  }

  Widget _recentTable() {
    const widths = [220.0, 72.0, 100.0, 88.0];
    const headers = ['Nama Laporan', 'Format', 'Tanggal', 'Status'];
    const data = <(String, String, String, String)>[];

    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Belum ada laporan diekspor.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return AdminTable(
      columnWidths: widths,
      headers: headers,
      rows: data.map((row) {
        final done = row.$4 == 'Selesai';
        return [
          Text(row.$1, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12)),
          Text(row.$2, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          Text(row.$3, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          _statusChip(row.$4, done),
        ];
      }).toList(),
    );
  }

  Widget _statusChip(String label, bool done) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: (done ? AppColors.success : AppColors.warning)
              .withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: done ? AppColors.success : AppColors.warning,
          ),
        ),
      ),
    );
  }

  Widget _chartTab(String title, String subtitle, IconData icon) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AdminSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(subtitle,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Center(
                  child: Text(
                    'Grafik interaktif — integrasi data menyusul',
                    style: TextStyle(fontSize: 12, color: AppColors.textLight),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reportCard(
    ({String title, String desc, IconData icon, Color color}) r,
  ) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: r.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(r.icon, size: 18, color: r.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                  Text(r.desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight,
                size: 14, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }

  List<({String title, String desc, IconData icon, Color color})>
      get _adminReports => [
            (title: 'Kehadiran Atlet', desc: 'Per dojo & kelas', icon: LucideIcons.clipboardList, color: AppColors.info),
            (title: 'Rekap Iuran', desc: 'Pemasukan periode', icon: LucideIcons.wallet, color: AppColors.primary),
            (title: 'Ujian Sabuk', desc: 'Peserta & kelulusan', icon: LucideIcons.award, color: AppColors.warning),
            (title: 'Event Kejuaraan', desc: 'Pendaftaran & biaya', icon: LucideIcons.trophy, color: AppColors.success),
            (title: 'Pertumbuhan Atlet', desc: 'Aktif vs nonaktif', icon: LucideIcons.trendingUp, color: AppColors.info),
            (title: 'Performa Dojo', desc: 'Perbandingan cabang', icon: LucideIcons.building2, color: AppColors.primary),
          ];

  List<({String title, String desc, IconData icon, Color color})>
      get _pengurusReports => [
            (title: 'Kehadiran Kelas', desc: AppSession.dojoName ?? 'Dojo Anda', icon: LucideIcons.clipboardList, color: AppColors.info),
            (title: 'Iuran Dojo', desc: 'Lunas & tunggak', icon: LucideIcons.wallet, color: AppColors.primary),
            (title: 'Absensi Pelatih', desc: 'Jadwal mingguan', icon: LucideIcons.userCheck, color: AppColors.success),
            (title: 'Ringkasan Atlet', desc: 'Status keanggotaan', icon: LucideIcons.users, color: AppColors.warning),
          ];
}
