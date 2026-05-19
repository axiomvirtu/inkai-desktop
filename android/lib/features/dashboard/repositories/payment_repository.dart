import '../../../core/api/api_client.dart';
import '../../../core/config/api_config.dart';
import '../models/payment_model.dart';

class PaymentRepository {
  PaymentBillType _parseType(String? t) {
    switch (t) {
      case 'ujianSabuk':
        return PaymentBillType.ujianSabuk;
      case 'kejuaraan':
        return PaymentBillType.kejuaraan;
      case 'kegiatanLain':
        return PaymentBillType.kegiatanLain;
      default:
        return PaymentBillType.iuran;
    }
  }

  String _typeToApi(PaymentBillType t) {
    switch (t) {
      case PaymentBillType.ujianSabuk:
        return 'ujianSabuk';
      case PaymentBillType.kejuaraan:
        return 'kejuaraan';
      case PaymentBillType.kegiatanLain:
        return 'kegiatanLain';
      case PaymentBillType.iuran:
        return 'iuran';
    }
  }

  PaymentBillStatus _parseStatus(String? s) {
    switch (s) {
      case 'lunas':
        return PaymentBillStatus.lunas;
      case 'pending':
        return PaymentBillStatus.pending;
      default:
        return PaymentBillStatus.belumBayar;
    }
  }

  String _statusToApi(PaymentBillStatus s) {
    switch (s) {
      case PaymentBillStatus.lunas:
        return 'lunas';
      case PaymentBillStatus.pending:
        return 'pending';
      case PaymentBillStatus.belumBayar:
        return 'belumBayar';
    }
  }

  PaymentBill billFromRow(Map<String, dynamic> e) => PaymentBill(
    id: e['id'].toString(),
    type: _parseType(e['bill_type']?.toString()),
    title: e['title']?.toString() ?? '',
    subtitle: e['subtitle']?.toString() ?? '',
    amountLabel: e['amount_label']?.toString() ?? '',
    amountRupiah: e['amount_rupiah'] as int? ?? 0,
    dueDateLabel: e['due_date_label']?.toString() ?? '',
    dueDate: e['due_date'] != null && e['due_date'].toString().isNotEmpty
        ? DateTime.tryParse(e['due_date'].toString())
        : null,
    status: _parseStatus(e['status']?.toString()),
    sourceId: e['source_id']?.toString(),
    sourceLabel: e['source_label']?.toString(),
    athleteId: e['athlete_id']?.toString(),
    athleteName: e['athlete_name']?.toString(),
    dojo: e['dojo']?.toString(),
    planId: e['plan_id']?.toString(),
    billingPeriodKey: e['billing_period_key']?.toString(),
  );

  Map<String, dynamic> billToApi(PaymentBill b) => {
    'id': b.id,
    'bill_type': _typeToApi(b.type),
    'title': b.title,
    'subtitle': b.subtitle,
    'amount_label': b.amountLabel,
    'amount_rupiah': b.amountRupiah,
    'due_date_label': b.dueDateLabel,
    'due_date': b.dueDate?.toIso8601String(),
    'status': _statusToApi(b.status),
    'source_id': b.sourceId,
    'source_label': b.sourceLabel,
    'athlete_id': b.athleteId,
    'athlete_name': b.athleteName,
    'dojo': b.dojo,
    'plan_id': b.planId,
    'billing_period_key': b.billingPeriodKey,
  };

  Future<List<PaymentBill>> fetchBills() async {
    final rows = await ApiClient.getList(ApiConfig.paymentBills);
    return rows.map(billFromRow).toList();
  }

  Future<void> syncBillsByType(PaymentBillType type, List<PaymentBill> bills) async {
    await ApiClient.post(
      '${ApiConfig.paymentBills}/sync-by-type',
      {
        'bill_type': _typeToApi(type),
        'bills': bills.map(billToApi).toList(),
      },
    );
  }

  Future<void> upsertBill(PaymentBill bill) async {
    await ApiClient.post(ApiConfig.paymentBills, billToApi(bill));
  }

  Future<void> updateBillStatus(String id, PaymentBillStatus status) async {
    await ApiClient.put(
      '${ApiConfig.paymentBills}/$id/status',
      {'status': _statusToApi(status)},
    );
  }

  Future<Map<PaymentBillType, PaymentFeeSetting>> fetchFeeSettings() async {
    final rows = await ApiClient.getList(ApiConfig.paymentFeeSettings);
    final map = <PaymentBillType, PaymentFeeSetting>{};
    for (final e in rows) {
      final type = _parseType(e['bill_type']?.toString());
      map[type] = PaymentFeeSetting(
        type: type,
        amountLabel: e['amount_label']?.toString() ?? '',
        keterangan: e['keterangan']?.toString() ?? '',
        updatedAt: DateTime.tryParse(e['updated_at']?.toString() ?? '') ?? DateTime.now(),
      );
    }
    return map;
  }

  Future<void> saveFeeSetting(PaymentBillType type, String amountLabel, String keterangan) async {
    await ApiClient.put(
      '${ApiConfig.paymentFeeSettings}/${_typeToApi(type)}',
      {'amount_label': amountLabel, 'keterangan': keterangan},
    );
  }

  IuranBillingFrequency _parseFreq(String? f) =>
      f == 'mingguan' ? IuranBillingFrequency.mingguan : IuranBillingFrequency.bulanan;

  Future<List<DojoIuranPlan>> fetchIuranPlans() async {
    final rows = await ApiClient.getList(ApiConfig.paymentIuranPlans);
    return rows.map((e) {
      return DojoIuranPlan(
        id: e['id'].toString(),
        dojoId: e['dojo_id']?.toString() ?? '',
        dojoName: e['dojo_name']?.toString() ?? '',
        name: e['name']?.toString() ?? '',
        targetCategory: e['target_category']?.toString() ?? 'Semua Atlet',
        frequency: _parseFreq(e['frequency']?.toString()),
        amountLabel: e['amount_label']?.toString() ?? '',
        keterangan: e['keterangan']?.toString() ?? '',
        autoGenerate: (e['auto_generate'] as int? ?? 1) == 1,
        isActive: (e['is_active'] as int? ?? 1) == 1,
        dueDayOfMonth: e['due_day_of_month'] as int? ?? 10,
        createdAt: DateTime.tryParse(e['created_at']?.toString() ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(e['updated_at']?.toString() ?? '') ?? DateTime.now(),
      );
    }).toList();
  }

  Map<String, dynamic> iuranPlanToApi(DojoIuranPlan p) => {
    'id': p.id,
    'dojo_id': p.dojoId,
    'dojo_name': p.dojoName,
    'name': p.name,
    'target_category': p.targetCategory,
    'frequency': p.frequency == IuranBillingFrequency.mingguan ? 'mingguan' : 'bulanan',
    'amount_label': p.amountLabel,
    'keterangan': p.keterangan,
    'auto_generate': p.autoGenerate,
    'is_active': p.isActive,
    'due_day_of_month': p.dueDayOfMonth,
  };

  Future<void> saveIuranPlan(DojoIuranPlan plan) async {
    await ApiClient.post(ApiConfig.paymentIuranPlans, iuranPlanToApi(plan));
  }

  Future<void> updateIuranPlan(DojoIuranPlan plan) async {
    await ApiClient.put(
      '${ApiConfig.paymentIuranPlans}/${plan.id}',
      iuranPlanToApi(plan),
    );
  }

  Future<void> deleteIuranPlan(String planId) async {
    await ApiClient.delete('${ApiConfig.paymentIuranPlans}/$planId');
  }
}
