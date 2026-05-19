import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/dashboard/screens/athlete_screen.dart';
import '../../features/dashboard/screens/dojo_screen.dart';
import '../../features/dashboard/screens/pelatih_screen.dart';
import '../../features/dashboard/screens/pengurus_screen.dart';
import '../../features/dashboard/screens/schedule_screen.dart';
import '../../features/dashboard/screens/payment_screen.dart';
import '../../features/dashboard/screens/laporan_screen.dart';
import '../../features/dashboard/screens/pengaturan_screen.dart';
import '../../features/dashboard/screens/manajemen_user_screen.dart';
import '../../features/dashboard/screens/ujian_sabuk_screen.dart';
import '../../features/dashboard/screens/event_kejuaraan_screen.dart';
import '../../features/dashboard/screens/parent_dashboard_screen.dart';
import '../../features/dashboard/screens/parent_progress_screen.dart';
import '../../features/dashboard/screens/parent_payment_screen.dart';
import '../../features/dashboard/screens/parent_schedule_screen.dart';
import '../../features/dashboard/screens/parent_notifications_screen.dart';
import '../../features/dashboard/screens/notification_management_screen.dart';
import 'role_features.dart';

class MenuEntry {
  final MenuId id;
  final String category;
  final IconData icon;
  final String label;
  final Widget Function() buildScreen;

  const MenuEntry({
    required this.id,
    required this.category,
    required this.icon,
    required this.label,
    required this.buildScreen,
  });
}

class MenuRegistry {
  MenuRegistry._();

  static const categoryOrder = [
    'MENU UTAMA',
    'AKTIVITAS',
    'KEUANGAN',
    'LAPORAN',
    'PENGATURAN',
    'PORTAL ORANG TUA',
  ];

  static final List<MenuEntry> _all = [
    MenuEntry(
      id: MenuId.dashboard,
      category: 'MENU UTAMA',
      icon: LucideIcons.layoutDashboard,
      label: 'Dashboard',
      buildScreen: () => const DashboardScreen(),
    ),
    MenuEntry(
      id: MenuId.atlet,
      category: 'MENU UTAMA',
      icon: LucideIcons.users,
      label: 'Atlet',
      buildScreen: () => const AthleteScreen(),
    ),
    MenuEntry(
      id: MenuId.dojo,
      category: 'MENU UTAMA',
      icon: LucideIcons.home,
      label: 'Dojo',
      buildScreen: () => const DojoScreen(),
    ),
    MenuEntry(
      id: MenuId.pelatih,
      category: 'MENU UTAMA',
      icon: LucideIcons.userCheck,
      label: 'Pelatih',
      buildScreen: () => const PelatihScreen(),
    ),
    MenuEntry(
      id: MenuId.pengurus,
      category: 'MENU UTAMA',
      icon: LucideIcons.shieldAlert,
      label: 'Pengurus',
      buildScreen: () => const PengurusScreen(),
    ),
    MenuEntry(
      id: MenuId.jadwalAbsensi,
      category: 'AKTIVITAS',
      icon: LucideIcons.calendar,
      label: 'Jadwal & Absensi',
      buildScreen: () => const ScheduleScreen(),
    ),
    MenuEntry(
      id: MenuId.ujianSabuk,
      category: 'AKTIVITAS',
      icon: LucideIcons.award,
      label: 'Ujian Sabuk',
      buildScreen: () => const UjianSabukScreen(),
    ),
    MenuEntry(
      id: MenuId.eventKejuaraan,
      category: 'AKTIVITAS',
      icon: LucideIcons.trophy,
      label: 'Event / Kejuaraan',
      buildScreen: () => const EventKejuaraanScreen(),
    ),
    MenuEntry(
      id: MenuId.kirimNotifikasi,
      category: 'AKTIVITAS',
      icon: LucideIcons.bell,
      label: 'Kirim Notifikasi',
      buildScreen: () => const NotificationManagementScreen(),
    ),
    MenuEntry(
      id: MenuId.iuranPembayaran,
      category: 'KEUANGAN',
      icon: LucideIcons.creditCard,
      label: 'Iuran & Pembayaran',
      buildScreen: () => const PaymentScreen(),
    ),
    MenuEntry(
      id: MenuId.laporan,
      category: 'LAPORAN',
      icon: LucideIcons.fileSpreadsheet,
      label: 'Laporan',
      buildScreen: () => const LaporanScreen(),
    ),
    MenuEntry(
      id: MenuId.pengaturan,
      category: 'PENGATURAN',
      icon: LucideIcons.settings,
      label: 'Pengaturan',
      buildScreen: () => const PengaturanScreen(),
    ),
    MenuEntry(
      id: MenuId.manajemenUser,
      category: 'PENGATURAN',
      icon: LucideIcons.users,
      label: 'Manajemen User',
      buildScreen: () => const ManajemenUserScreen(),
    ),
    MenuEntry(
      id: MenuId.parentBeranda,
      category: 'PORTAL ORANG TUA',
      icon: LucideIcons.layoutDashboard,
      label: 'Dashboard Anak',
      buildScreen: () => const ParentDashboardScreen(),
    ),
    MenuEntry(
      id: MenuId.parentProgress,
      category: 'PORTAL ORANG TUA',
      icon: LucideIcons.trendingUp,
      label: 'Progress Anak',
      buildScreen: () => const ParentProgressScreen(),
    ),
    MenuEntry(
      id: MenuId.parentPembayaran,
      category: 'PORTAL ORANG TUA',
      icon: LucideIcons.wallet,
      label: 'Pembayaran',
      buildScreen: () => const ParentPaymentScreen(),
    ),
    MenuEntry(
      id: MenuId.parentJadwal,
      category: 'PORTAL ORANG TUA',
      icon: LucideIcons.calendar,
      label: 'Jadwal',
      buildScreen: () => const ParentScheduleScreen(),
    ),
    MenuEntry(
      id: MenuId.parentNotifikasi,
      category: 'PORTAL ORANG TUA',
      icon: LucideIcons.bell,
      label: 'Notifikasi',
      buildScreen: () => const ParentNotificationsScreen(),
    ),
  ];

  static List<MenuEntry> entriesForRole(AppRole role) {
    return _all.where((e) => RoleFeatures.canAccess(e.id, role)).toList();
  }

  /// Menu untuk bottom navigation mobile (prioritas umum).
  static List<MenuEntry> mobileNavEntries(AppRole role) {
    final visible = entriesForRole(role);
    final priority = role == AppRole.orangTua
        ? [
            MenuId.parentBeranda,
            MenuId.parentJadwal,
            MenuId.parentPembayaran,
            MenuId.parentNotifikasi,
          ]
        : [
            MenuId.dashboard,
            MenuId.atlet,
            MenuId.dojo,
            MenuId.jadwalAbsensi,
            if (role.canManagePayments) MenuId.iuranPembayaran,
          ];
    final result = <MenuEntry>[];
    for (final id in priority) {
      if (result.length >= 5) break;
      final match = visible.where((e) => e.id == id);
      if (match.isNotEmpty) result.add(match.first);
    }
    if (result.length < 5) {
      for (final e in visible) {
        if (result.length >= 5) break;
        if (!result.contains(e)) result.add(e);
      }
    }
    return result;
  }
}
