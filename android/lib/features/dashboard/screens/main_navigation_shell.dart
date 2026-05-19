import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/menu_registry.dart';
import '../../../core/config/role_features.dart';
import '../../../core/navigation/dashboard_navigation.dart';
import '../data/payment_store.dart';
import '../models/payment_model.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/parent_children_scope.dart';
import '../widgets/parent_child_switcher.dart';
import '../../../core/navigation/sidebar_state.dart';
import '../../../core/providers/auth_provider.dart';

class MainNavigationShell extends StatefulWidget {
  final AppRole role;

  const MainNavigationShell({super.key, required this.role});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;
  int _mobileSelectedIndex = 0;
  late List<MenuEntry> _menus;
  late List<MenuEntry> _mobileNav;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _menus = MenuRegistry.entriesForRole(widget.role);
    _mobileNav = MenuRegistry.mobileNavEntries(widget.role);
    DashboardNavigation.onNavigate = _navigateToMenu;
    SidebarState.instance.addListener(_handleSidebarToggle);
  }

  @override
  void dispose() {
    SidebarState.instance.removeListener(_handleSidebarToggle);
    if (DashboardNavigation.onNavigate == _navigateToMenu) {
      DashboardNavigation.onNavigate = null;
    }
    super.dispose();
  }

  void _handleSidebarToggle() {
    if (!mounted) return;
    // Buka drawer jika di mobile
    if (MediaQuery.of(context).size.width <= 1000) {
      if (_scaffoldKey.currentState?.isDrawerOpen == false) {
        _scaffoldKey.currentState?.openDrawer();
      } else {
        _scaffoldKey.currentState?.closeDrawer();
      }
    }
  }

  void _navigateToMenu(MenuId menuId, {PaymentListFilter? paymentFilter}) {
    final index = _menus.indexWhere((m) => m.id == menuId);
    if (index < 0) return;
    if (paymentFilter != null) {
      PaymentStore.instance.pendingFilter = paymentFilter;
    }
    setState(() => _selectedIndex = index);
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _logout() async {
    await AuthProvider.instance.logout();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  Widget _buildMobileDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(2),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/Logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.role == AppRole.orangTua ? 'PORTAL' : 'INKAI',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          widget.role == AppRole.orangTua ? 'ORANG TUA' : 'KAB. PASURUAN',
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_roleIcon(widget.role), size: 14, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        AppSession.roleLabel(widget.role),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (widget.role == AppRole.orangTua) const ParentChildSwitcher(vertical: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (var i = 0; i < _menus.length; i++)
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop(); // Close drawer
                      _onItemTapped(i);
                    },
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: _selectedIndex == i ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _menus[i].icon,
                            color: _selectedIndex == i ? Colors.white : AppColors.textSecondary,
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _menus[i].label,
                            style: TextStyle(
                              color: _selectedIndex == i ? Colors.white : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: _selectedIndex == i ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close drawer
                      _logout();
                    },
                    icon: const Icon(LucideIcons.logOut, size: 16, color: AppColors.error),
                    label: const Text('Keluar', style: TextStyle(fontSize: 12, color: AppColors.error, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                      side: BorderSide(color: AppColors.error.withValues(alpha: 0.2)),
                      backgroundColor: AppColors.error.withValues(alpha: 0.05),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_menus.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tidak ada menu untuk role ini.'),
              const SizedBox(height: 12),
              TextButton(onPressed: _logout, child: const Text('Kembali ke Login')),
            ],
          ),
        ),
      );
    }

    final safeIndex = _selectedIndex.clamp(0, _menus.length - 1);
    if (safeIndex != _selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedIndex = safeIndex);
      });
    }

    Widget shell(Widget child) {
      if (widget.role != AppRole.orangTua) return child;
      return ParentChildrenScope(child: child);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 1000) {
          return shell(
            Scaffold(
              backgroundColor: AppColors.background,
              body: ListenableBuilder(
                listenable: SidebarState.instance,
                builder: (context, _) {
                  return Row(
                    children: [
                      _buildDesktopSidebar(),
                      Expanded(child: _menus[safeIndex].buildScreen()),
                    ],
                  );
                },
              ),
            ),
          );
        }

        final isSimpleRole = widget.role == AppRole.orangTua || widget.role == AppRole.pelatih;

        if (isSimpleRole) {
          final mobileIndex = _mobileNav.indexWhere(
            (e) => e.id == _menus[safeIndex].id,
          );
          final bottomIndex = mobileIndex >= 0 ? mobileIndex : 0;

          return shell(
            Scaffold(
              key: _scaffoldKey,
              backgroundColor: AppColors.background,
              drawer: _buildMobileDrawer(),
              body: SafeArea(
                child: _menus[safeIndex].buildScreen(),
              ),
              bottomNavigationBar: _mobileNav.length <= 1
                  ? null
                  : Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: BottomNavigationBar(
                        currentIndex: bottomIndex.clamp(0, _mobileNav.length - 1),
                        onTap: (i) {
                          final target = _menus.indexWhere((m) => m.id == _mobileNav[i].id);
                          if (target >= 0) _onItemTapped(target);
                        },
                        type: BottomNavigationBarType.fixed,
                        selectedItemColor: AppColors.primary,
                        unselectedItemColor: const Color(0xFF9CA3AF),
                        backgroundColor: Colors.white,
                        elevation: 0,
                        selectedFontSize: 10,
                        unselectedFontSize: 10,
                        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, height: 1.5),
                        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, height: 1.5),
                        items: _mobileNav
                            .map(
                              (e) => BottomNavigationBarItem(
                                icon: Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Icon(e.icon, size: 20),
                                ),
                                activeIcon: Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Icon(e.icon, size: 20, color: AppColors.primary),
                                ),
                                label: _shortLabel(e.label),
                              ),
                            )
                            .toList(),
                      ),
                    ),
            ),
          );
        }

        // Admin/Operator/Trainer layout using gorgeous category hubs that slide up!
        final currentMenu = _menus[safeIndex];
        int activeBottomIndex = 0;
        if (currentMenu.id == MenuId.dashboard) {
          activeBottomIndex = 0;
        } else if (currentMenu.category == 'MENU UTAMA') {
          activeBottomIndex = 1;
        } else if (currentMenu.category == 'AKTIVITAS') {
          activeBottomIndex = 2;
        } else if (currentMenu.category == 'KEUANGAN' || currentMenu.category == 'LAPORAN') {
          activeBottomIndex = 3;
        } else if (currentMenu.category == 'PENGATURAN') {
          activeBottomIndex = 4;
        }

        return shell(
          Scaffold(
            key: _scaffoldKey,
            backgroundColor: AppColors.background,
            drawer: null, // Completely hide the side menu drawer on mobile!
            body: SafeArea(
              child: _menus[safeIndex].buildScreen(),
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                currentIndex: activeBottomIndex,
                onTap: (i) {
                  if (i == 0) {
                    final target = _menus.indexWhere((m) => m.id == MenuId.dashboard);
                    if (target >= 0) _onItemTapped(target);
                  } else if (i == 1) {
                    _showCategoryBottomSheet(
                      title: 'Master Data',
                      subtitle: 'Kelola data inti keanggotaan dan kepengurusan INKAI.',
                      entries: _menus.where((e) => e.category == 'MENU UTAMA' && e.id != MenuId.dashboard).toList(),
                    );
                  } else if (i == 2) {
                    _showCategoryBottomSheet(
                      title: 'Aktivitas',
                      subtitle: 'Kelola jadwal latihan, absensi, ujian sabuk, dan turnamen.',
                      entries: _menus.where((e) => e.category == 'AKTIVITAS').toList(),
                    );
                  } else if (i == 3) {
                    _showCategoryBottomSheet(
                      title: 'Keuangan & Laporan',
                      subtitle: 'Cek pembayaran iuran bulanan dan ekspor data laporan.',
                      entries: _menus.where((e) => e.category == 'KEUANGAN' || e.category == 'LAPORAN').toList(),
                    );
                  } else if (i == 4) {
                    _showCategoryBottomSheet(
                      title: 'Pengaturan',
                      subtitle: 'Konfigurasi hak akses user dan pengaturan umum aplikasi.',
                      entries: _menus.where((e) => e.category == 'PENGATURAN').toList(),
                    );
                  }
                },
                type: BottomNavigationBarType.fixed,
                selectedItemColor: AppColors.primary,
                unselectedItemColor: const Color(0xFF9CA3AF),
                backgroundColor: Colors.white,
                elevation: 0,
                selectedFontSize: 10,
                unselectedFontSize: 10,
                selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, height: 1.5),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, height: 1.5),
                items: const [
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.layoutDashboard, size: 20),
                    ),
                    activeIcon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.layoutDashboard, size: 20, color: AppColors.primary),
                    ),
                    label: 'Beranda',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.users, size: 20),
                    ),
                    activeIcon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.users, size: 20, color: AppColors.primary),
                    ),
                    label: 'Master Data',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.calendarDays, size: 20),
                    ),
                    activeIcon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.calendarDays, size: 20, color: AppColors.primary),
                    ),
                    label: 'Aktivitas',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.creditCard, size: 20),
                    ),
                    activeIcon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.creditCard, size: 20, color: AppColors.primary),
                    ),
                    label: 'Keuangan',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.settings, size: 20),
                    ),
                    activeIcon: Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(LucideIcons.settings, size: 20, color: AppColors.primary),
                    ),
                    label: 'Pengaturan',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showCategoryBottomSheet({
    required String title,
    required String subtitle,
    required List<MenuEntry> entries,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final visual = _getMenuVisuals(entry.id);
                    return InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        final targetIndex = _menus.indexWhere((m) => m.id == entry.id);
                        if (targetIndex >= 0) {
                          setState(() => _selectedIndex = targetIndex);
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [visual.startColor, visual.endColor],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(entry.icon, color: visual.iconColor, size: 22),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.label.split(' ').first,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  _MenuVisuals _getMenuVisuals(MenuId id) {
    switch (id) {
      case MenuId.atlet:
        return const _MenuVisuals(startColor: Color(0xFFFFEBEB), endColor: Color(0xFFFFCDCD), iconColor: Color(0xFFC62828));
      case MenuId.dojo:
        return const _MenuVisuals(startColor: Color(0xFFE3F2FD), endColor: Color(0xFFBBDEFB), iconColor: Color(0xFF1565C0));
      case MenuId.pelatih:
        return const _MenuVisuals(startColor: Color(0xFFE8F5E9), endColor: Color(0xFFC8E6C9), iconColor: Color(0xFF2E7D32));
      case MenuId.pengurus:
        return const _MenuVisuals(startColor: Color(0xFFECEFF1), endColor: Color(0xFFCFD8DC), iconColor: Color(0xFF37474F));
      case MenuId.jadwalAbsensi:
        return const _MenuVisuals(startColor: Color(0xFFF3E5F5), endColor: Color(0xFFE1BEE7), iconColor: Color(0xFF6A1B9A));
      case MenuId.ujianSabuk:
        return const _MenuVisuals(startColor: Color(0xFFFFF8E1), endColor: Color(0xFFFFE082), iconColor: Color(0xFFF57F17));
      case MenuId.eventKejuaraan:
        return const _MenuVisuals(startColor: Color(0xFFFFF3E0), endColor: Color(0xFFFFE0B2), iconColor: Color(0xFFE65100));
      case MenuId.kirimNotifikasi:
        return const _MenuVisuals(startColor: Color(0xFFE0F7FA), endColor: Color(0xFFB2EBF2), iconColor: Color(0xFF00838F));
      case MenuId.iuranPembayaran:
        return const _MenuVisuals(startColor: Color(0xFFE8F5E9), endColor: Color(0xFFC8E6C9), iconColor: Color(0xFF2E7D32));
      case MenuId.laporan:
        return const _MenuVisuals(startColor: Color(0xFFE0F2F1), endColor: Color(0xFFB2DFDB), iconColor: Color(0xFF00695C));
      case MenuId.pengaturan:
        return const _MenuVisuals(startColor: Color(0xFFF5F5F5), endColor: Color(0xFFE0E0E0), iconColor: Color(0xFF424242));
      case MenuId.manajemenUser:
        return const _MenuVisuals(startColor: Color(0xFFE0F7FA), endColor: Color(0xFFB2EBF2), iconColor: Color(0xFF006064));
      default:
        return const _MenuVisuals(startColor: Color(0xFFF5F5F5), endColor: Color(0xFFE0E0E0), iconColor: AppColors.primary);
    }
  }

  String _shortLabel(String label) {
    if (label.length <= 10) return label;
    if (label.startsWith('Jadwal')) return 'Jadwal';
    if (label.startsWith('Iuran')) return 'Iuran';
    return label.split(' ').first;
  }

  Widget _buildDesktopSidebar() {
    final isCollapsed = SidebarState.instance.isCollapsed;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: isCollapsed ? 70 : 260,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(isCollapsed ? 15 : 20, 20, isCollapsed ? 15 : 20, 12),
            child: Column(
              crossAxisAlignment: isCollapsed ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  child: Row(
                    mainAxisAlignment: isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(2),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/Logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      if (!isCollapsed) ...[
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.role == AppRole.orangTua ? 'PORTAL' : 'INKAI',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              widget.role == AppRole.orangTua ? 'ORANG TUA' : 'KAB. PASURUAN',
                              style: const TextStyle(
                                color: AppColors.textLight,
                                fontWeight: FontWeight.bold,
                                fontSize: 9,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(_roleIcon(widget.role), size: 14, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            AppSession.roleLabel(widget.role),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (widget.role == AppRole.orangTua && !isCollapsed) const ParentChildSwitcher(vertical: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (var i = 0; i < _menus.length; i++)
                  _buildSidebarItem(i, isCollapsed),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: SizedBox(
                      width: isCollapsed ? 46 : 236,
                      child: isCollapsed
                          ? IconButton(
                              onPressed: _logout,
                              icon: const Icon(LucideIcons.logOut, size: 16, color: AppColors.error),
                              tooltip: 'Keluar',
                              style: IconButton.styleFrom(
                                side: BorderSide(color: AppColors.error.withValues(alpha: 0.2)),
                                backgroundColor: AppColors.error.withValues(alpha: 0.05),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                            )
                          : OutlinedButton.icon(
                              onPressed: _logout,
                              icon: const Icon(LucideIcons.logOut, size: 16, color: AppColors.error),
                              label: const Text('Keluar', style: TextStyle(fontSize: 12, color: AppColors.error, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 40),
                                side: BorderSide(color: AppColors.error.withValues(alpha: 0.2)),
                                backgroundColor: AppColors.error.withValues(alpha: 0.05),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _roleIcon(AppRole role) {
    switch (role) {
      case AppRole.admin:
        return LucideIcons.shieldCheck;
      case AppRole.pengurusKabupaten:
      case AppRole.pengurusDojo:
        return LucideIcons.users;
      case AppRole.pelatih:
        return LucideIcons.userCheck;
      case AppRole.orangTua:
        return LucideIcons.heart;
    }
  }

  Widget _buildCategoryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 16, 6),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textLight,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSidebarItem(int index, bool isCollapsed) {
    final item = _menus[index];
    final isSelected = _selectedIndex == index;

    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Container(
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Row(
            children: [
              Icon(
                item.icon,
                color: isSelected ? Colors.white : AppColors.textSecondary,
                size: 18,
              ),
              if (!isCollapsed) ...[
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarFooterCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(2),
            child: ClipOval(
              child: Image.asset(
                'assets/images/Logo.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '"Disiplin hari ini, prestasi esok hari."',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              height: 1.4,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuVisuals {
  final Color startColor;
  final Color endColor;
  final Color iconColor;
  const _MenuVisuals({required this.startColor, required this.endColor, required this.iconColor});
}
