import 'package:flutter/material.dart';
import '../../../core/navigation/sidebar_state.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Top bar & header
// ---------------------------------------------------------------------------

class AdminTopBar extends StatelessWidget {
  final String searchHint;

  const AdminTopBar({super.key, this.searchHint = 'Cari...'});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (!isMobile) ...[
            InkWell(
              onTap: () => SidebarState.instance.toggle(),
              child: const Icon(LucideIcons.menu, size: 20, color: AppColors.textPrimary),
            ),
            const SizedBox(width: 12),
          ],
          const Spacer(),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppSession.roleLabel(AppSession.role),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  AppSession.dojoName ?? 'INKAI Pusat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminPageHeader extends StatelessWidget {
  final String title;
  final String breadcrumb;
  final List<Widget>? actions;

  const AdminPageHeader({
    super.key,
    required this.title,
    required this.breadcrumb,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          breadcrumb,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        if (actions != null && actions!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions!,
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Stat cards
// ---------------------------------------------------------------------------

class AdminStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color bg;

  const AdminStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 188,
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: accent),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                    height: 1.1,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: accent,
                    height: 1.1,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textLight,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminStatsRow extends StatelessWidget {
  final List<AdminStatCard> cards;

  const AdminStatsRow({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => cards[i],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section card & tab bar
// ---------------------------------------------------------------------------

class AdminSectionCard extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  /// Isi area sisa tinggi (untuk tabel/scroll di dalam [Expanded]).
  final bool fillHeight;

  const AdminSectionCard({
    super.key,
    this.title,
    required this.child,
    this.padding,
    this.fillHeight = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: fillHeight ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Text(
                title!,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          if (fillHeight) Expanded(child: content) else content,
        ],
      ),
    );
  }
}

class AdminPillTabBar extends StatelessWidget {
  final TabController controller;
  final List<String> tabs;

  const AdminPillTabBar({
    super.key,
    required this.controller,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.all(4),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        tabs: tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tabel dengan lebar kolom tetap (aman, tanpa Expanded di scroll)
// ---------------------------------------------------------------------------

class AdminTable extends StatelessWidget {
  final List<double> columnWidths;
  final List<String> headers;
  final List<List<Widget>> rows;
  final void Function(int index)? onRowTap;
  final int? selectedIndex;

  const AdminTable({
    super.key,
    required this.columnWidths,
    required this.headers,
    required this.rows,
    this.onRowTap,
    this.selectedIndex,
  });

  double get _totalWidth =>
      columnWidths.fold<double>(0, (sum, w) => sum + w);

  @override
  Widget build(BuildContext context) {
    final table = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _headerRow(),
        for (var i = 0; i < rows.length; i++) _dataRow(i, rows[i]),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _totalWidth) {
          return table;
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: _totalWidth, child: table),
        );
      },
    );
  }

  Widget _headerRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB),
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < headers.length; i++)
            SizedBox(
              width: columnWidths[i],
              child: Text(
                headers[i],
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dataRow(int index, List<Widget> cells) {
    final selected = selectedIndex == index;
    return InkWell(
      onTap: onRowTap != null ? () => onRowTap!(index) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.06)
              : null,
          border: const Border(
            bottom: BorderSide(color: AppColors.border),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (var i = 0; i < cells.length; i++)
              SizedBox(
                width: columnWidths[i],
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: cells[i],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout helpers
// ---------------------------------------------------------------------------

/// Isi halaman admin standar: top bar + header + stats opsional + konten scroll.
class AdminPageScaffold extends StatelessWidget {
  final String searchHint;
  final String title;
  final String breadcrumb;
  final List<Widget>? actions;
  final List<AdminStatCard>? stats;
  final Widget? belowStats;
  final Widget body;

  const AdminPageScaffold({
    super.key,
    required this.searchHint,
    required this.title,
    required this.breadcrumb,
    required this.body,
    this.actions,
    this.stats,
    this.belowStats,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AdminTopBar(searchHint: searchHint),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminPageHeader(
                    title: title,
                    breadcrumb: breadcrumb,
                    actions: actions,
                  ),
                  if (stats != null) ...[
                    const SizedBox(height: 10),
                    AdminStatsRow(cards: stats!),
                  ],
                  if (belowStats != null) ...[
                    const SizedBox(height: 10),
                    belowStats!,
                  ],
                  const SizedBox(height: 10),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dua kolom responsif untuk area [Expanded].
class AdminSplitPanel extends StatelessWidget {
  final Widget left;
  final Widget right;
  final double breakpoint;

  const AdminSplitPanel({
    super.key,
    required this.left,
    required this.right,
    this.breakpoint = 800,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return ListView(
            children: [
              left,
              const SizedBox(height: 12),
              right,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: SingleChildScrollView(child: left),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: SingleChildScrollView(child: right),
            ),
          ],
        );
      },
    );
  }
}

Widget adminExportButton({VoidCallback? onPressed}) {
  return OutlinedButton.icon(
    onPressed: onPressed ?? () {},
    icon: const Icon(LucideIcons.download, size: 14),
    label: const Text('Export', style: TextStyle(fontSize: 12)),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
  );
}

Widget adminPrimaryButton(String label, {VoidCallback? onPressed, IconData? icon}) {
  return FilledButton.icon(
    onPressed: onPressed ?? () {},
    icon: Icon(icon ?? LucideIcons.plus, size: 14),
    label: Text(label, style: const TextStyle(fontSize: 12)),
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
  );
}

Widget adminPeriodeDropdown({
  required String value,
  required ValueChanged<String> onChanged,
  List<String> options = const ['Mei 2026', 'April 2026', 'Maret 2026'],
}) {
  return Container(
    height: 32,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.border),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isDense: true,
        style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
        items: options
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ),
  );
}

