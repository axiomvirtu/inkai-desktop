import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';
import '../../../core/theme/app_colors.dart';
import '../data/payment_permissions.dart';
import '../data/payment_store.dart';
import '../models/payment_model.dart';
import '../widgets/dojo_iuran_plan_sheet.dart';
import '../widgets/payment_top_bar.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  PaymentBillType? _typeFilter;
  PaymentListFilter? _navFilter;

  AppRole get _role => AppSession.role;

  bool get _hasSettingsTab =>
      PaymentPermissions.feeTypesForRole(_role).isNotEmpty ||
      PaymentPermissions.canManageDojoIuran(_role);

  @override
  void initState() {
    super.initState();
    PaymentStore.instance.initialize();
    _tabController = TabController(
      length: _hasSettingsTab ? 2 : 1,
      vsync: this,
    );
    _applyPendingFilter();
    PaymentStore.instance.addListener(_onStoreChanged);
  }

  void _applyPendingFilter() {
    final filter = PaymentStore.instance.pendingFilter;
    if (filter != null) {
      _navFilter = filter;
      if (filter.type != null) _typeFilter = filter.type;
    }
    PaymentStore.instance.clearPendingFilter();
  }

  PaymentListFilter get _currentFilter => PaymentListFilter(
        type: _typeFilter ?? _navFilter?.type,
        sourceId: _navFilter?.sourceId,
        athleteId: _navFilter?.athleteId,
      );

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    PaymentStore.instance.removeListener(_onStoreChanged);
    _tabController.dispose();
    super.dispose();
  }

  List<PaymentBill> get _filteredBills {
    var bills = PaymentStore.instance.billsForFilter(_currentFilter);
    if (_role == AppRole.pengurusDojo) {
      final dojo = AppSession.dojoName;
      if (dojo != null) {
        bills = bills.where((b) => b.dojo == dojo).toList();
      }
      bills = bills.where((b) => b.type == PaymentBillType.iuran).toList();
    }
    return bills;
  }

  @override
  Widget build(BuildContext context) {
    final bills = _filteredBills;
    final unpaid = bills.where((b) => b.status.canPay).length;
    final lunas = bills.where((b) => b.status == PaymentBillStatus.lunas).length;
    final feeTypes = PaymentPermissions.feeTypesForRole(_role);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const PaymentTopBar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 10),
                  _buildStatsRow(bills.length, unpaid, lunas),
                  const SizedBox(height: 10),
                  if (_navFilter?.sourceId != null) ...[
                    _buildNavBanner(),
                    const SizedBox(height: 8),
                  ],
                  _buildTabBar(feeTypes),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildPaymentListTab(bills),
                        if (_hasSettingsTab)
                          PaymentPermissions.canManageDojoIuran(_role)
                              ? _buildDojoTariffTab()
                              : _buildFeeInputTab(feeTypes),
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

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PaymentPermissions.paymentScreenTitle(_role),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _role == AppRole.pengurusDojo
                    ? 'Dashboard  ›  ${AppSession.dojoName ?? "Dojo"}  ›  Tarif Iuran'
                    : 'Dashboard  ›  Keuangan  ›  Daftar Pembayaran',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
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
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(int total, int unpaid, int lunas) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stat('Total Tagihan', '$total', 'Semua jenis', LucideIcons.receipt, AppColors.primary, const Color(0xFFFFEBEE)),
        const SizedBox(width: 10),
        _stat('Belum Lunas', '$unpaid', 'Perlu tindak lanjut', LucideIcons.alertCircle, AppColors.warning, const Color(0xFFFFF3E0)),
        const SizedBox(width: 10),
        _stat('Lunas', '$lunas', 'Tercatat', LucideIcons.checkCircle2, AppColors.success, const Color(0xFFE8F8F0)),
      ],
    );
  }

  Widget _stat(
    String title,
    String value,
    String sub,
    IconData icon,
    Color iconColor,
    Color bg,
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
                color: bg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textSecondary)),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1)),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textLight)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(List<PaymentBillType> feeTypes) {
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
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        tabs: [
          Tab(
            text: _role == AppRole.pengurusDojo
                ? 'Tagihan Iuran Dojo'
                : 'Daftar Pembayaran',
          ),
          if (_hasSettingsTab)
            Tab(text: PaymentPermissions.inputBiayaTitle(_role)),
        ],
      ),
    );
  }

  Widget _buildNavBanner() {
    final f = _navFilter!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.filter, size: 14, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Filter: ${f.type?.label ?? "Tagihan"} · ${f.sourceId}',
              style: const TextStyle(fontSize: 11, color: AppColors.primary),
            ),
          ),
          TextButton(
            onPressed: () => setState(() {
              _navFilter = null;
              _typeFilter = null;
            }),
            child: const Text('Hapus', style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentListTab(List<PaymentBill> bills) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                Expanded(child: _typeFilterChips()),
                if (PaymentPermissions.canMarkPaid(_role))
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(LucideIcons.checkCheck, size: 14),
                    label: const Text('Verifikasi', style: TextStyle(fontSize: 11)),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 800, // Minimum lebar untuk tabel
                child: Column(
                  children: [
                    _tableHeader(),
                    Expanded(
                      child: bills.isEmpty
                          ? const Center(
                              child: Text(
                                'Tidak ada data pembayaran',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.textSecondary),
                              ),
                            )
                          : ListView.builder(
                              itemCount: bills.length,
                              itemBuilder: (context, i) => _tableRow(bills[i], i.isOdd),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeFilterChips() {
    final types = <PaymentBillType?>[
      null,
      if (_role != AppRole.pengurusDojo) ...PaymentBillType.values,
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: types.map((t) {
          final label = t?.label ?? 'Semua';
          final selected = _typeFilter == t;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              label: Text(label, style: const TextStyle(fontSize: 10)),
              selected: selected,
              onSelected: (_) => setState(() {
                _typeFilter = t;
                if (t != _navFilter?.type) _navFilter = null;
              }),
              selectedColor: AppColors.primary.withValues(alpha: 0.12),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: selected ? AppColors.primary : AppColors.textSecondary,
                fontSize: 10,
              ),
              visualDensity: VisualDensity.compact,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _tableHeader() {
    return Container(
      color: const Color(0xFFF9FAFB),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: const Row(
        children: [
          Expanded(flex: 2, child: Text('Jenis', style: _th)),
          Expanded(flex: 3, child: Text('Keterangan', style: _th)),
          Expanded(flex: 2, child: Text('Atlet', style: _th)),
          Expanded(flex: 2, child: Text('Nominal', style: _th)),
          Expanded(flex: 2, child: Text('Jatuh Tempo', style: _th)),
          Expanded(flex: 2, child: Text('Status', style: _th)),
          SizedBox(width: 72, child: Text('Aksi', style: _th)),
        ],
      ),
    );
  }

  static const _th = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.bold,
    color: AppColors.textSecondary,
  );

  Widget _tableRow(PaymentBill bill, bool alt) {
    return Container(
      color: alt ? const Color(0xFFFAFAFA) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(_typeIcon(bill.type), size: 14, color: _typeColor(bill.type)),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(bill.type.label,
                      style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bill.title,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(bill.subtitle,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textLight),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              bill.athleteName ?? '—',
              style: const TextStyle(fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(bill.amountLabel,
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bill.dueDate != null
                      ? PaymentBill.formatDueDate(bill.dueDate!)
                      : '—',
                  style: TextStyle(
                    fontSize: 10,
                    color: bill.isOverdue ? AppColors.error : AppColors.textSecondary,
                    fontWeight:
                        bill.isOverdue ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                if (bill.isOverdue)
                  const Text('Terlambat',
                      style: TextStyle(fontSize: 9, color: AppColors.error)),
              ],
            ),
          ),
          Expanded(flex: 2, child: _statusChip(bill.status)),
          SizedBox(
            width: 72,
            child: PaymentPermissions.canMarkPaid(_role) && bill.status.canPay
                ? TextButton(
                    onPressed: () {
                      PaymentStore.instance.markPaid(bill.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${bill.title} ditandai lunas'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 28),
                    ),
                    child: const Text('Lunas', style: TextStyle(fontSize: 10)),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(PaymentBillStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(status.label,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600, color: status.color)),
    );
  }

  Widget _buildFeeInputTab(List<PaymentBillType> feeTypes) {
    final store = PaymentStore.instance;
    return ListView(
      padding: const EdgeInsets.only(top: 4),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF2980B9).withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.info, size: 16, color: Color(0xFF2980B9)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  PaymentPermissions.inputBiayaHint(_role),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF2980B9),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final type in feeTypes) ...[
          _feeInputCard(type, store.feeSettings[type]!),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildDojoTariffTab() {
    final dojoId = AppSession.dojoId;
    final dojoName = AppSession.dojoName;
    if (dojoId == null || dojoName == null) {
      return const Center(
        child: Text(
          'Konteks dojo tidak ditemukan. Login ulang sebagai Pengurus Dojo.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      );
    }
    final store = PaymentStore.instance;
    final plans = store.iuranPlansForDojo(dojoId);

    return ListView(
      padding: const EdgeInsets.only(top: 4),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF27AE60).withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.home, size: 16, color: Color(0xFF27AE60)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dojoName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF27AE60),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      PaymentPermissions.inputBiayaHint(_role),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF2E7D32),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showDojoIuranPlanSheet(
                  context,
                  dojoId: dojoId,
                  dojoName: dojoName,
                ),
                icon: const Icon(LucideIcons.plus, size: 14),
                label: const Text('Tambah Paket', style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () {
                store.syncRoutineIuranBills(dojoId: dojoId);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tagihan periode ini diperbarui'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(LucideIcons.refreshCw, size: 14),
              label: const Text('Sync', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (plans.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Column(
              children: [
                Icon(LucideIcons.wallet, size: 40, color: AppColors.textLight),
                SizedBox(height: 8),
                Text(
                  'Belum ada paket iuran',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                SizedBox(height: 4),
                Text(
                  'Tambahkan paket untuk mengatur iuran rutin per kategori atlet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          )
        else
          for (final plan in plans) ...[
            _DojoIuranPlanCard(
              plan: plan,
              onEdit: () => showDojoIuranPlanSheet(
                context,
                dojoId: dojoId,
                dojoName: dojoName,
                existing: plan,
              ),
              onToggle: (active) => store.toggleIuranPlanActive(plan.id, active),
              onDelete: () {
                store.deleteIuranPlan(plan.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Paket "${plan.name}" dihapus'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _feeInputCard(PaymentBillType type, PaymentFeeSetting setting) {
    final amountCtrl = TextEditingController(text: setting.amountLabel);
    final ketCtrl = TextEditingController(text: setting.keterangan);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_typeIcon(type), size: 18, color: _typeColor(type)),
              const SizedBox(width: 8),
              Text(
                'Biaya ${type.label}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: amountCtrl,
            decoration: InputDecoration(
              labelText: 'Nominal',
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: ketCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Keterangan',
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                if (!PaymentPermissions.canSetFee(_role, type)) return;
                PaymentStore.instance.setFeeSetting(
                  type,
                  amountCtrl.text,
                  ketCtrl.text,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Biaya ${type.label} disimpan'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Simpan Biaya', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  IconData _typeIcon(PaymentBillType type) {
    switch (type) {
      case PaymentBillType.iuran:
        return LucideIcons.wallet;
      case PaymentBillType.ujianSabuk:
        return LucideIcons.award;
      case PaymentBillType.kejuaraan:
        return LucideIcons.trophy;
      case PaymentBillType.kegiatanLain:
        return LucideIcons.calendar;
    }
  }

  Color _typeColor(PaymentBillType type) {
    switch (type) {
      case PaymentBillType.iuran:
        return AppColors.primary;
      case PaymentBillType.ujianSabuk:
        return const Color(0xFF8E44AD);
      case PaymentBillType.kejuaraan:
        return const Color(0xFFF39C12);
      case PaymentBillType.kegiatanLain:
        return const Color(0xFF2980B9);
    }
  }
}

class _DojoIuranPlanCard extends StatelessWidget {
  final DojoIuranPlan plan;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const _DojoIuranPlanCard({
    required this.plan,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: plan.isActive
              ? AppColors.primary.withValues(alpha: 0.25)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  plan.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: plan.isActive
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              Switch(
                value: plan.isActive,
                activeThumbColor: AppColors.primary,
                onChanged: onToggle,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _chip(plan.targetCategory, AppColors.primary),
              _chip('Rutin ${plan.frequency.label.toLowerCase()}', const Color(0xFF2980B9)),
              if (plan.autoGenerate)
                _chip('Otomatis', AppColors.success)
              else
                _chip('Manual', AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            plan.amountLabel,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (plan.keterangan.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                plan.keterangan,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
          if (plan.frequency == IuranBillingFrequency.bulanan)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Jatuh tempo setiap tanggal ${plan.dueDayOfMonth}',
                style: const TextStyle(fontSize: 10, color: AppColors.textLight),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(LucideIcons.pencil, size: 14),
                label: const Text('Ubah', style: TextStyle(fontSize: 11)),
              ),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(LucideIcons.trash2, size: 14, color: AppColors.error),
                label: const Text(
                  'Hapus',
                  style: TextStyle(fontSize: 11, color: AppColors.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
