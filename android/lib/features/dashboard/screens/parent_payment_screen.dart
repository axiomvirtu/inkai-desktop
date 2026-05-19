import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../data/payment_store.dart';
import '../models/parent_child_model.dart';
import '../models/payment_model.dart';
import '../widgets/parent_children_scope.dart';
import '../widgets/parent_top_bar.dart';

class ParentPaymentScreen extends StatelessWidget {
  const ParentPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = ParentChildrenScope.of(context);

    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              const ParentTopBar(),
              Expanded(
                child: ListenableBuilder(
                  listenable: PaymentStore.instance,
                  builder: (context, _) {
                    PaymentStore.instance.initialize();
                    if (!notifier.hasChildren) {
                      return const ParentNoChildrenPlaceholder(
                        subtitle:
                            'Data pembayaran akan tampil setelah anak terdaftar di sistem.',
                      );
                    }
                    if (notifier.hasMultiple) {
                      return _ParentPaymentAllChildrenBody(
                        children: notifier.children,
                      );
                    }
                    return _ParentPaymentSingleChildBody(
                      child: notifier.selected!,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ParentPaymentAllChildrenBody extends StatelessWidget {
  final List<ParentChildModel> children;

  const _ParentPaymentAllChildrenBody({required this.children});

  @override
  Widget build(BuildContext context) {
    final childIds = children.map((c) => c.id).toList();
    final store = PaymentStore.instance;
    final iuranBundles = store.iuranBundlesForParentChildren(childIds);
    final otherDue = store.nonIuranDueBillsForParentChildren(childIds);
    final paid = store.paidBillsForParentChildren(childIds);

    final dueTotal = iuranBundles.fold<int>(
          0,
          (s, b) => s + b.totalForChildCount(b.childCount),
        ) +
        otherDue.fold<int>(0, (s, b) => s + b.amountRupiah);

    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pembayaran',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tagihan aktif · ${children.length} anak',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _compactSummary(dueTotal),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const TabBar(
                padding: EdgeInsets.all(4),
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                unselectedLabelStyle:
                    TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                tabs: [
                  Tab(text: 'Tagihan Aktif'),
                  Tab(text: 'Riwayat'),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ActiveBillsAllChildrenTab(
                  iuranBundles: iuranBundles,
                  otherDue: otherDue,
                ),
                _RiwayatTab(paid: paid, showChildName: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

class _ParentPaymentSingleChildBody extends StatelessWidget {
  final ParentChildModel child;

  const _ParentPaymentSingleChildBody({required this.child});

  @override
  Widget build(BuildContext context) {
    final store = PaymentStore.instance;
    final dueBills = store.dueBillsForParentChild(child.id);
    final paid = store.paidBillsForParentChild(child.id);

    return DefaultTabController(
      key: ValueKey(child.id),
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pembayaran',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tagihan aktif · ${child.name}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _compactSummary(
                  dueBills.fold<int>(0, (s, b) => s + b.amountRupiah),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const TabBar(
                padding: EdgeInsets.all(4),
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                unselectedLabelStyle:
                    TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                tabs: [
                  Tab(text: 'Tagihan Aktif'),
                  Tab(text: 'Riwayat'),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ActiveBillsSingleChildTab(dueBills: dueBills),
                _RiwayatTab(paid: paid, showChildName: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

class _ActiveBillsAllChildrenTab extends StatelessWidget {
  final List<ParentIuranBundle> iuranBundles;
  final List<PaymentBill> otherDue;

  const _ActiveBillsAllChildrenTab({
    required this.iuranBundles,
    required this.otherDue,
  });

  @override
  Widget build(BuildContext context) {
    final isEmpty = iuranBundles.isEmpty && otherDue.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        if (isEmpty)
          _emptyActiveBills()
        else ...[
          for (final bundle in iuranBundles) ...[
            _CompactIuranBundleCard(bundle: bundle),
            const SizedBox(height: 6),
          ],
          for (final bill in otherDue) ...[
            _CompactDueBillTile(bill: bill, showAthleteName: true),
            const SizedBox(height: 6),
          ],
        ],
      ],
    );
  }
}

class _ActiveBillsSingleChildTab extends StatelessWidget {
  final List<PaymentBill> dueBills;

  const _ActiveBillsSingleChildTab({required this.dueBills});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        if (dueBills.isEmpty)
          _emptyActiveBills()
        else
          for (final bill in dueBills) ...[
            _CompactDueBillTile(bill: bill, showAthleteName: false),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

Widget _compactSummary(int total) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.08),
          Colors.white,
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
    ),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            LucideIcons.wallet,
            size: 18,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Total tagihan aktif',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        Text(
          PaymentBill.formatRupiah(total),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    ),
  );
}

Widget _emptyActiveBills() {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Center(
      child: Column(
        children: [
          Icon(
            LucideIcons.checkCircle2,
            size: 36,
            color: AppColors.success.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tidak ada tagihan aktif',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

class _CompactIuranBundleCard extends StatefulWidget {
  final ParentIuranBundle bundle;

  const _CompactIuranBundleCard({required this.bundle});

  @override
  State<_CompactIuranBundleCard> createState() => _CompactIuranBundleCardState();
}

class _CompactIuranBundleCardState extends State<_CompactIuranBundleCard> {
  late int _selectedChildCount;

  @override
  void initState() {
    super.initState();
    _selectedChildCount = widget.bundle.childCount;
  }

  @override
  Widget build(BuildContext context) {
    final bundle = widget.bundle;
    final total = bundle.totalForChildCount(_selectedChildCount);
    final names = bundle.childBills
        .map((b) => b.athleteName?.split(' ').first ?? 'Anak')
        .join(', ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: bundle.hasOverdue
              ? AppColors.error.withValues(alpha: 0.35)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  LucideIcons.users,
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
                      bundle.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$names · ${PaymentBill.formatRupiah(bundle.amountPerChild)}/anak',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                PaymentBill.formatRupiah(total),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              PopupMenuButton<int>(
                initialValue: _selectedChildCount,
                onSelected: (v) => setState(() => _selectedChildCount = v),
                offset: const Offset(0, 36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                itemBuilder: (context) => List.generate(
                  bundle.childCount,
                  (i) => PopupMenuItem(
                    value: i + 1,
                    child: Text(
                      'Bayar ${i + 1} anak',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Bayar $_selectedChildCount anak',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        LucideIcons.chevronDown,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () =>
                    _payBundle(context, bundle, _selectedChildCount),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  minimumSize: const Size(0, 36),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Bayar', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _payBundle(BuildContext context, ParentIuranBundle bundle, int count) {
    final bills = bundle.billsForChildCount(count);
    final names = bills.map((b) => b.athleteName?.split(' ').first).join(', ');
    PaymentStore.instance.markPaidMany(bills.map((b) => b.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pembayaran ${bundle.title} untuk $count anak ($names) — simulasi',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _CompactDueBillTile extends StatelessWidget {
  final PaymentBill bill;
  final bool showAthleteName;

  const _CompactDueBillTile({
    required this.bill,
    required this.showAthleteName,
  });

  @override
  Widget build(BuildContext context) {
    final isLate = bill.isOverdue;
    final accent = isLate
        ? AppColors.error
        : bill.isDeadlineSoon
            ? AppColors.warning
            : AppColors.primary;

    final meta = <String>[
      if (showAthleteName && bill.athleteName != null) bill.athleteName!,
      bill.type.label,
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: isLate
              ? AppColors.error.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 40,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bill.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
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
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bill.amountLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
              TextButton(
                onPressed: () {
                  PaymentStore.instance.markPaid(bill.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${bill.title} — simulasi'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Bayar', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RiwayatTab extends StatefulWidget {
  final List<PaymentBill> paid;
  final bool showChildName;

  const _RiwayatTab({required this.paid, required this.showChildName});

  @override
  State<_RiwayatTab> createState() => _RiwayatTabState();
}

class _RiwayatTabState extends State<_RiwayatTab> {
  static const _pageSize = 10;
  int _page = 0;

  @override
  void didUpdateWidget(covariant _RiwayatTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.paid.length != widget.paid.length) {
      _page = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paid = widget.paid;
    if (paid.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              LucideIcons.history,
              size: 40,
              color: AppColors.textLight.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 10),
            const Text(
              'Belum ada riwayat pembayaran',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    final totalPages = (paid.length / _pageSize).ceil();
    final safePage = _page.clamp(0, totalPages - 1);
    if (safePage != _page) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _page = safePage);
      });
    }

    final start = safePage * _pageSize;
    final pageItems = paid.skip(start).take(_pageSize).toList();
    final from = start + 1;
    final to = start + pageItems.length;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            itemCount: pageItems.length,
            itemBuilder: (context, index) {
              final bill = pageItems[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        LucideIcons.checkCircle2,
                        size: 18,
                        color: AppColors.success.withValues(alpha: 0.95),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bill.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.showChildName && bill.athleteName != null
                                ? '${bill.athleteName} · ${bill.type.label} · ${bill.amountLabel}'
                                : '${bill.type.label} · ${bill.amountLabel}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Lunas',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (totalPages > 1)
          _RiwayatPagination(
            currentPage: safePage,
            totalPages: totalPages,
            from: from,
            to: to,
            total: paid.length,
            onPageChanged: (p) => setState(() => _page = p),
          ),
      ],
    );
  }
}

class _RiwayatPagination extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int from;
  final int to;
  final int total;
  final ValueChanged<int> onPageChanged;

  const _RiwayatPagination({
    required this.currentPage,
    required this.totalPages,
    required this.from,
    required this.to,
    required this.total,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Menampilkan $from–$to dari $total',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          _pageArrow(
            LucideIcons.chevronLeft,
            enabled: currentPage > 0,
            onTap: () => onPageChanged(currentPage - 1),
          ),
          ..._visiblePageNumbers().map((p) {
            if (p < 0) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('…', style: TextStyle(color: AppColors.textLight)),
              );
            }
            return _pageNum(
              '${p + 1}',
              active: p == currentPage,
              onTap: () => onPageChanged(p),
            );
          }),
          _pageArrow(
            LucideIcons.chevronRight,
            enabled: currentPage < totalPages - 1,
            onTap: () => onPageChanged(currentPage + 1),
          ),
        ],
      ),
    );
  }

  List<int> _visiblePageNumbers() {
    if (totalPages <= 5) {
      return List.generate(totalPages, (i) => i);
    }
    final pages = <int>{currentPage};
    if (currentPage > 0) pages.add(currentPage - 1);
    if (currentPage < totalPages - 1) pages.add(currentPage + 1);
    pages.add(0);
    pages.add(totalPages - 1);
    final sorted = pages.toList()..sort();
    final result = <int>[];
    for (var i = 0; i < sorted.length; i++) {
      if (i > 0 && sorted[i] - sorted[i - 1] > 1) result.add(-1);
      result.add(sorted[i]);
    }
    return result;
  }

  Widget _pageNum(String label, {required bool active, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: active ? null : Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : AppColors.textPrimary,
            fontSize: 12,
            fontWeight: active ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _pageArrow(
    IconData icon, {
    required bool enabled,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: enabled ? AppColors.border : AppColors.textLight,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.textPrimary : AppColors.textLight,
        ),
      ),
    );
  }
}

