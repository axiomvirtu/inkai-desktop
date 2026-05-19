import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/config/role_features.dart';
import '../providers/dashboard_provider.dart';
import '../../../../core/navigation/sidebar_state.dart';
import '../widgets/profile_header_widget.dart';
import '../widgets/notification_bell_widget.dart';
import '../../../../core/services/onesignal_service.dart';
import '../../../../core/services/update_checker_service.dart';
import '../models/belt_exam_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _chartFilter = '6 Bulan Terakhir';
  late Future<List<Map<String, String>>> _announcementsFuture;

  @override
  void initState() {
    super.initState();
    DashboardProvider.instance.fetchDashboardData();
    _announcementsFuture = OneSignalService.fetchNotifications();
    
    // Jalankan pengecekan update setelah frame pertama selesai dirender
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UpdateCheckerService.checkUpdate(context);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Menyesuaikan background mockup desktop yang soft
      body: Column(
        children: [
          _buildTopBar(),
          ValueListenableBuilder<Map<String, dynamic>?>(
            valueListenable: UpdateCheckerService.updateNotifier,
            builder: (context, updateData, _) {
              if (updateData == null) return const SizedBox.shrink();
              
              final latestVersion = updateData['latest_version'];
              final apkUrl = updateData['apk_url'];
              
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  border: Border(
                    bottom: BorderSide(color: Colors.orange.shade200, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.system_update, color: Colors.orange.shade800, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pembaruan Aplikasi Tersedia (v$latestVersion). Tingkatkan performa dan nikmati fitur terbaru.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    TextButton.icon(
                      onPressed: () async {
                        final uri = Uri.parse(apkUrl);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      icon: const Icon(Icons.download, size: 14),
                      label: const Text('Update Sekarang', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.orange.shade800,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          ListenableBuilder(
            listenable: DashboardProvider.instance,
            builder: (context, _) {
              if (DashboardProvider.instance.isLoading) {
                return const Expanded(
                  child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                );
              }
              return Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: _buildMainContent(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 800;
        return Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              if (!isMobile || AuthProvider.instance.role == AppRole.orangTua) ...[
                InkWell(
                  onTap: () => SidebarState.instance.toggle(),
                  child: const Icon(LucideIcons.menu, size: 20, color: AppColors.textPrimary),
                ),
                const SizedBox(width: 12),
              ],
              const Spacer(),
              const NotificationBellWidget(),
              const SizedBox(width: 14),
              const ProfileHeaderWidget(),
            ],
          ),
        );
      },
    );
  }

  String _getCurrentDateFormatted() {
    final now = DateTime.now();
    final days = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    final months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    final dayName = days[now.weekday == 7 ? 0 : now.weekday];
    final monthName = months[now.month - 1];
    return '$dayName, ${now.day} $monthName ${now.year}';
  }

  Widget _buildMainContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 800;
        final isTablet = constraints.maxWidth >= 800 && constraints.maxWidth < 1100;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            if (isMobile)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      ListenableBuilder(
                        listenable: AuthProvider.instance,
                        builder: (context, _) => Text('Selamat datang, ${AuthProvider.instance.role.label}', style: const TextStyle(color: AppColors.textSecondary)),
                      ),
                      const SizedBox(width: 6),
                      const Text('👋', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.calendar, size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 10),
                        Text(_getCurrentDateFormatted(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          ListenableBuilder(
                            listenable: AuthProvider.instance,
                            builder: (context, _) => Text('Selamat datang, ${AuthProvider.instance.role.label}', style: const TextStyle(color: AppColors.textSecondary)),
                          ),
                          const SizedBox(width: 6),
                          const Text('👋', style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.calendar, size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 10),
                        Text(_getCurrentDateFormatted(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(width: 10),
                        const Icon(LucideIcons.chevronDown, size: 16, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 24),

            // Stat Cards Row Layout Responsif
            ListenableBuilder(
              listenable: DashboardProvider.instance,
              builder: (context, _) {
                final summary = DashboardProvider.instance.summary;
                int crossAxisCount = isMobile ? 2 : (isTablet ? 3 : 6);
                
                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 85, // Fixed height makes them extremely compact and professional!
                  children: [
                    _buildStatCard('TOTAL ATLET', summary.totalAthletes.toString(), summary.totalAthletes > 0 ? 'Data terdaftar' : 'Belum ada data', LucideIcons.users, Colors.red, isMobile),
                    _buildStatCard('TOTAL DOJO', summary.totalDojo.toString(), summary.totalDojo > 0 ? 'Data terdaftar' : 'Belum ada data', LucideIcons.home, Colors.blue, isMobile),
                    _buildStatCard('PELATIH', summary.totalPelatih.toString(), summary.totalPelatih > 0 ? 'Data terdaftar' : 'Belum ada data', LucideIcons.userCheck, Colors.green, isMobile),
                    _buildStatCard('PENGURUS', summary.totalPengurus.toString(), summary.totalPengurus > 0 ? 'Data terdaftar' : 'Belum ada data', LucideIcons.shield, Colors.orange, isMobile),
                    _buildStatCard('IURAN BULAN INI', 'Rp 0', 'Belum ada data', LucideIcons.wallet, Colors.purple, isMobile),
                    _buildStatCard('PEMBAYARAN PENDING', 'Rp 0', 'Belum ada transaksi', LucideIcons.creditCard, Colors.teal, isMobile),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Pembagian Tata Letak Utama (Desktop: Aksi Cepat & Jadwal di Kiri, Pengumuman di Kanan)
            if (isMobile || isTablet)
              Column(
                children: [
                  _buildQuickActions(isMobile, isTablet),
                  const SizedBox(height: 24),
                  _buildAnnouncementContainer(),
                  const SizedBox(height: 24),
                  _buildScheduleContainer(),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        _buildQuickActions(isMobile, isTablet),
                        const SizedBox(height: 24),
                        _buildScheduleContainer(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 3,
                    child: _buildAnnouncementContainer(),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, String sub, IconData icon, Color color, bool isMobile) {
    final padding = isMobile ? 8.0 : 12.0;
    final iconSize = isMobile ? 14.0 : 18.0;
    final iconPadding = isMobile ? 4.0 : 6.0;
    final titleSize = isMobile ? 8.0 : 10.0;
    final valueSize = isMobile ? 13.0 : 15.0;
    final subSize = isMobile ? 8.0 : 10.0;
    final spaceBetween = isMobile ? 6.0 : 10.0;
    final bottomMargin = isMobile ? 4.0 : 8.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(iconPadding),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: iconSize),
              ),
              SizedBox(width: spaceBetween),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: valueSize,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: bottomMargin),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: subSize,
              color: AppColors.textSecondary.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartContainer(String title) {
    return Container(
      height: 380,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                initialValue: _chartFilter,
                onSelected: (val) {
                  setState(() => _chartFilter = val);
                  // Pada implementasi asli, panggil provider untuk reload data grafik di sini
                },
                position: PopupMenuPosition.under,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: '1 Bulan Terakhir', child: Text('1 Bulan Terakhir', style: TextStyle(fontSize: 12))),
                  PopupMenuItem(value: '6 Bulan Terakhir', child: Text('6 Bulan Terakhir', style: TextStyle(fontSize: 12))),
                  PopupMenuItem(value: '1 Tahun Terakhir', child: Text('1 Tahun Terakhir', style: TextStyle(fontSize: 12))),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_chartFilter, style: const TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      const Icon(LucideIcons.chevronDown, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChartLegend('Total Atlet', Colors.red),
                const SizedBox(width: 16),
                _buildChartLegend('Atlet Aktif', Colors.black),
              ],
            ),
          ),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 24, bottom: 8),
              child: GrowthChart(),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Des 2023', 'Jan 2024', 'Feb 2024', 'Mar 2024', 'Apr 2024', 'Mei 2024']
                  .map((m) => Padding(
                        padding: const EdgeInsets.only(right: 24.0),
                        child: Text(m, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 2,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildScheduleContainer() {

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(child: Text('Jadwal Terdekat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              const Text('Lihat Semua', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Center(
              child: Text(
                'Tidak ada jadwal latihan terdekat.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary.withValues(alpha: 0.7)),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildPaymentSummaryContainer() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ringkasan Pembayaran Iuran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(
                  width: 130,
                  height: 130,
                  child: CustomPaint(
                    painter: DonutChartPainter(),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '0%',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Lunas',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildPaymentLegendItem('Lunas', 'Rp 0 (0%)', Colors.green),
          _buildPaymentLegendItem('Pending', 'Rp 0 (0%)', Colors.orange),
          _buildPaymentLegendItem('Belum Bayar', 'Rp 0 (0%)', Colors.red),
          const Divider(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Tagihan:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              Text('Rp 0', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentLegendItem(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 11))),
          Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTableContainer(String title, List<String> headers, List<List<dynamic>> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              const Text('Lihat Semua', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.folderOpen, size: 28, color: Colors.grey.withValues(alpha: 0.5)),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada data terbaru.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              ),
            )
          else
            Theme(
              data: Theme.of(context).copyWith(dividerColor: const Color(0xFFF3F4F6)),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFF3F4F6)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                    dataRowMaxHeight: 52,
                    horizontalMargin: 16,
                    columnSpacing: 24,
                    columns: headers
                        .map((h) => DataColumn(
                              label: Text(
                                h,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ))
                        .toList(),
                    rows: rows.map((row) {
                      return DataRow(
                        cells: row.map((cell) {
                          if (cell is Widget) {
                            return DataCell(cell);
                          }
                          return DataCell(
                            Text(
                              cell.toString(),
                              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                            ),
                          );
                        }).toList(),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statusBadge(String label, {Color color = Colors.green}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }




  Widget _buildAnnouncementContainer() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(child: Text('Pengumuman Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              const Text('Lihat Semua', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Map<String, String>>>(
            future: _announcementsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                ));
              }
              final list = snapshot.data ?? [];
              if (list.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Center(
                    child: Text(
                      'Tidak ada pengumuman terbaru.',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary.withValues(alpha: 0.7)),
                    ),
                  ),
                );
              }
              return Column(
                children: list.take(2).map((item) {
                  final title = item['title'] ?? 'Pengumuman';
                  final body = item['body'] ?? '';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(LucideIcons.megaphone, color: Colors.orange, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text(body, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }


  Widget _buildQuickActions(bool isMobile, bool isTablet) {
    final cols = 3;
    final spacing = isMobile ? 8.0 : 16.0;
    final gridHeight = isMobile ? 70.0 : (isTablet ? 80.0 : 85.0);

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Aksi Cepat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: gridHeight,
            children: [
              _buildQuickActionItem(LucideIcons.userPlus, 'Tambah Atlet', Colors.red, isMobile, () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gunakan menu samping kiri untuk mengelola Atlet')),
                );
              }),
              _buildQuickActionItem(LucideIcons.home, 'Tambah Dojo', Colors.blue, isMobile, () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gunakan menu samping kiri untuk mengelola Dojo')),
                );
              }),
              _buildQuickActionItem(LucideIcons.award, 'Jadwalkan Ujian', Colors.green, isMobile, () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gunakan menu samping kiri untuk mengelola Ujian Sabuk')),
                );
              }),
              _buildQuickActionItem(LucideIcons.megaphone, 'Buat Pengumuman', Colors.orange, isMobile, () {
                if (AuthProvider.instance.role == AppRole.pelatih) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pelatih tidak memiliki akses untuk membuat pengumuman.')),
                  );
                } else {
                  _showSendNotificationDialog(context);
                }
              }),
              _buildQuickActionItem(LucideIcons.wallet, 'Catat Pembayaran', Colors.purple, isMobile, () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gunakan menu samping kiri untuk mengelola Iuran')),
                );
              }),
              _buildQuickActionItem(LucideIcons.fileText, 'Laporan Bulanan', Colors.teal, isMobile, () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Laporan bulanan siap diunduh di tab Laporan')),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(IconData icon, String label, Color color, bool isMobile, VoidCallback onTap) {
    final iconSize = isMobile ? 16.0 : 20.0;
    final padding = isMobile ? 6.0 : 10.0;
    final textSize = isMobile ? 8.5 : 10.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.1)),
            ),
            child: Icon(icon, color: color, size: iconSize),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: textSize, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showSendNotificationDialog(BuildContext context) {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    bool isSending = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                width: 400,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(LucideIcons.megaphone, color: Colors.orange, size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Kirim Pengumuman (Push)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        if (!isSending)
                          IconButton(
                            icon: const Icon(LucideIcons.x, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pesan akan terkirim secara instan sebagai push notification ke HP semua atlet, pelatih, dan pengurus.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    
                    const Text('Judul Pengumuman', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleController,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Masukkan judul (contoh: Latihan Diliburkan)',
                        hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Colors.orange, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    const Text('Isi Pengumuman / Pesan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: bodyController,
                      maxLines: 4,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan lengkap di sini...',
                        hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Colors.orange, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (!isSending)
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
                          ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: isSending
                              ? null
                              : () async {
                                  final title = titleController.text.trim();
                                  final body = bodyController.text.trim();
                                  if (title.isEmpty || body.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Judul dan isi pengumuman tidak boleh kosong!'),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                    return;
                                  }

                                  setState(() {
                                    isSending = true;
                                  });

                                  final success = await OneSignalService.sendNotification(title, body);

                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          success
                                              ? 'Pengumuman push notification berhasil dikirim ke semua anggota!'
                                              : 'Gagal mengirim pengumuman. Periksa koneksi backend Anda.',
                                        ),
                                        backgroundColor: success ? Colors.green : AppColors.error,
                                      ),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: isSending
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                                )
                              : const Text('Kirim Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class GrowthChart extends StatelessWidget {
  const GrowthChart({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: GrowthChartPainter(),
    );
  }
}

class GrowthChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintRed = Paint()
      ..color = Colors.red
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final paintBlack = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final dotPaintRed = Paint()..color = Colors.red;
    final dotPaintBlack = Paint()..color = Colors.black87;

    final pathRed = Path();
    final pathBlack = Path();

    final dataRed = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
    final dataBlack = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0];

    for (int i = 0; i < dataRed.length; i++) {
      double x = size.width * (i / (dataRed.length - 1));
      double yRed = size.height * (1 - dataRed[i]);
      double yBlack = size.height * (1 - dataBlack[i]);

      if (i == 0) {
        pathRed.moveTo(x, yRed);
        pathBlack.moveTo(x, yBlack);
      } else {
        pathRed.lineTo(x, yRed);
        pathBlack.lineTo(x, yBlack);
      }

      canvas.drawCircle(Offset(x, yRed), 4, dotPaintRed);
      canvas.drawCircle(Offset(x, yBlack), 4, dotPaintBlack);
    }

    canvas.drawPath(pathRed, paintRed);
    canvas.drawPath(pathBlack, paintBlack);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DonutChartPainter extends CustomPainter {
  const DonutChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = 14.0;

    final paintLunas = Paint()
      ..color = Colors.green
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintPending = Paint()
      ..color = Colors.orange
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintBackground = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, paintBackground);

    // Draw arcs (currently 0% data — arcs will show once real data is connected)
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);
    canvas.drawArc(rect, -1.5708, 0.0, false, paintLunas);
    canvas.drawArc(rect, -1.5708, 0.0, false, paintPending);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}