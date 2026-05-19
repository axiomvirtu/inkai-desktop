import 'package:flutter/foundation.dart';
import '../models/belt_exam_model.dart';
import '../models/championship_model.dart';
import '../models/payment_model.dart';
import '../repositories/payment_repository.dart';

class PaymentStore extends ChangeNotifier {
  PaymentStore._();

  static final PaymentStore instance = PaymentStore._();

  final PaymentRepository _repo = PaymentRepository();
  final List<PaymentBill> _bills = [];
  final Map<PaymentBillType, PaymentFeeSetting> _feeSettings = {};
  final List<DojoIuranPlan> _iuranPlans = [];
  PaymentListFilter? pendingFilter;
  bool _cloudLoaded = false;

  List<PaymentBill> get bills => List.unmodifiable(_bills);
  Map<PaymentBillType, PaymentFeeSetting> get feeSettings =>
      Map.unmodifiable(_feeSettings);

  List<DojoIuranPlan> iuranPlansForDojo(String dojoId) =>
      _iuranPlans.where((p) => p.dojoId == dojoId).toList();

  DojoIuranPlan? iuranPlanById(String planId) {
    for (final p in _iuranPlans) {
      if (p.id == planId) return p;
    }
    return null;
  }

  static const _dojoAthletes =
      <String, List<({String id, String name, List<String> categories})>>{};

  List<PaymentBill> billsForFilter(PaymentListFilter? filter) {
    if (filter == null) return bills;
    return bills.where((b) {
      if (filter.type != null && b.type != filter.type) return false;
      if (filter.sourceId != null && b.sourceId != filter.sourceId) return false;
      if (filter.athleteId != null && b.athleteId != filter.athleteId) {
        return false;
      }
      return true;
    }).toList();
  }

  List<PaymentBill> billsForParentChild(String parentChildId) {
    final athleteId = parentChildAthleteIds[parentChildId];
    if (athleteId == null) return [];
    return bills.where((b) => b.athleteId == athleteId).toList();
  }

  List<PaymentBill> billsForParentChildren(Iterable<String> parentChildIds) {
    final ids = parentChildIds
        .map((id) => parentChildAthleteIds[id])
        .whereType<String>()
        .toSet();
    if (ids.isEmpty) return [];
    return bills.where((b) => b.athleteId != null && ids.contains(b.athleteId)).toList();
  }

  /// Tagihan yang masih harus dibayar (belum lunas).
  List<PaymentBill> dueBillsForParentChild(String parentChildId) =>
      billsForParentChild(parentChildId).where((b) => b.status.canPay).toList();

  /// Riwayat pembayaran lunas, terurut terbaru dulu.
  List<PaymentBill> paidBillsForParentChild(String parentChildId) =>
      _sortPaidNewestFirst(
        billsForParentChild(parentChildId)
            .where((b) => b.status == PaymentBillStatus.lunas),
      );

  List<PaymentBill> paidBillsForParentChildren(Iterable<String> parentChildIds) =>
      _sortPaidNewestFirst(
        billsForParentChildren(parentChildIds)
            .where((b) => b.status == PaymentBillStatus.lunas),
      );

  List<PaymentBill> _sortPaidNewestFirst(Iterable<PaymentBill> paid) {
    final list = paid.toList();
    list.sort((a, b) {
      final ad = a.dueDate ?? DateTime(1970);
      final bd = b.dueDate ?? DateTime(1970);
      return bd.compareTo(ad);
    });
    return list;
  }

  List<ParentIuranBundle> iuranBundlesForParentChildren(
    Iterable<String> parentChildIds,
  ) {
    final dueIuran = billsForParentChildren(parentChildIds)
        .where((b) => b.type == PaymentBillType.iuran && b.status.canPay)
        .toList();
    final grouped = <String, List<PaymentBill>>{};
    for (final bill in dueIuran) {
      grouped.putIfAbsent(bill.title, () => []).add(bill);
    }
    return grouped.entries
        .map(
          (e) => ParentIuranBundle(
            title: e.key,
            amountPerChild: e.value.first.amountRupiah,
            childBills: e.value,
          ),
        )
        .toList()
      ..sort((a, b) => a.title.compareTo(b.title));
  }

  List<PaymentBill> nonIuranDueBillsForParentChildren(
    Iterable<String> parentChildIds,
  ) =>
      billsForParentChildren(parentChildIds)
          .where((b) => b.type != PaymentBillType.iuran && b.status.canPay)
          .toList();

  List<ParentPaymentAlert> alertsForParentChildren(
    Iterable<String> parentChildIds,
  ) {
    final alerts = <ParentPaymentAlert>[];
    for (final id in parentChildIds) {
      alerts.addAll(alertsForParentChild(id));
    }
    final seen = <String>{};
    return alerts.where((a) => seen.add(a.id)).toList()
      ..sort((a, b) {
        const order = {
          ParentPaymentAlertKind.keterlambatanIuran: 0,
          ParentPaymentAlertKind.batasWaktuKegiatan: 1,
          ParentPaymentAlertKind.pembayaranWajib: 2,
        };
        return (order[a.kind] ?? 3).compareTo(order[b.kind] ?? 3);
      });
  }

  void markPaidMany(Iterable<String> billIds) {
    var changed = false;
    for (final billId in billIds) {
      final idx = _bills.indexWhere((b) => b.id == billId);
      if (idx < 0) continue;
      _bills[idx] = _bills[idx].copyWith(status: PaymentBillStatus.lunas);
      _persistBillStatus(billId, PaymentBillStatus.lunas);
      changed = true;
    }
    if (changed) notifyListeners();
  }

  List<ParentPaymentAlert> alertsForParentChild(String parentChildId) {
    final childBills = billsForParentChild(parentChildId);
    final alerts = <ParentPaymentAlert>[];

    for (final bill in childBills) {
      if (bill.status == PaymentBillStatus.lunas) continue;

      if (bill.type == PaymentBillType.iuran && bill.isOverdue) {
        alerts.add(
          ParentPaymentAlert(
            id: 'alert-late-${bill.id}',
            kind: ParentPaymentAlertKind.keterlambatanIuran,
            title: 'Keterlambatan Pembayaran Iuran',
            message:
                'Iuran ${bill.title} untuk ${bill.athleteName ?? "anak Anda"} telah melewati jatuh tempo. Segera lunasi agar keanggotaan tetap aktif.',
            amountLabel: bill.amountLabel,
            deadlineLabel: bill.dueDateLabel,
            bill: bill,
          ),
        );
      } else if (bill.type.isActivityDeadline &&
          (bill.isOverdue || bill.isDeadlineSoon)) {
        alerts.add(
          ParentPaymentAlert(
            id: 'alert-act-${bill.id}',
            kind: bill.isOverdue
                ? ParentPaymentAlertKind.batasWaktuKegiatan
                : ParentPaymentAlertKind.batasWaktuKegiatan,
            title: bill.isOverdue
                ? 'Batas Pembayaran Kegiatan Terlewati'
                : 'Batas Waktu Pembayaran Kegiatan',
            message: bill.isOverdue
                ? 'Pembayaran ${bill.type.label} (${bill.sourceLabel ?? bill.title}) sudah lewat batas. ${bill.athleteName ?? "Anak Anda"} mungkin tidak dapat mengikuti kegiatan.'
                : 'Lunasi sebelum batas waktu agar ${bill.athleteName ?? "anak Anda"} dapat mengikuti ${bill.type.label}.',
            amountLabel: bill.amountLabel,
            deadlineLabel: bill.dueDateLabel,
            bill: bill,
          ),
        );
      } else if (bill.status.canPay) {
        alerts.add(
          ParentPaymentAlert(
            id: 'alert-due-${bill.id}',
            kind: ParentPaymentAlertKind.pembayaranWajib,
            title: 'Pembayaran Perlu Dilakukan',
            message: '${bill.title} — ${bill.subtitle}',
            amountLabel: bill.amountLabel,
            deadlineLabel: bill.dueDateLabel,
            bill: bill,
          ),
        );
      }
    }

    alerts.sort((a, b) {
      const order = {
        ParentPaymentAlertKind.keterlambatanIuran: 0,
        ParentPaymentAlertKind.batasWaktuKegiatan: 1,
        ParentPaymentAlertKind.pembayaranWajib: 2,
      };
      return (order[a.kind] ?? 3).compareTo(order[b.kind] ?? 3);
    });
    return alerts;
  }

  List<PaymentBill> billsForExamSession(String sessionId) =>
      bills.where(
        (b) =>
            b.type == PaymentBillType.ujianSabuk && b.sourceId == sessionId,
      ).toList();

  List<PaymentBill> billsForEvent(String eventId) => bills.where(
        (b) => b.type == PaymentBillType.kejuaraan && b.sourceId == eventId,
      ).toList();

  void clearPendingFilter() => pendingFilter = null;

  /// Muat tagihan, pengaturan biaya, dan paket iuran dari Cloudflare D1.
  Future<void> loadFromCloud() async {
    if (_cloudLoaded) return;
    try {
      final bills = await _repo.fetchBills();
      _bills.clear();
      _bills.addAll(bills);

      final fees = await _repo.fetchFeeSettings();
      if (fees.isNotEmpty) {
        _feeSettings.clear();
        _feeSettings.addAll(fees);
      } else {
        _initFeeSettings();
        for (final e in _feeSettings.entries) {
          await _repo.saveFeeSetting(e.key, e.value.amountLabel, e.value.keterangan);
        }
      }

      final plans = await _repo.fetchIuranPlans();
      _iuranPlans.clear();
      _iuranPlans.addAll(plans);

      _cloudLoaded = true;
    } catch (e) {
      debugPrint('PaymentStore loadFromCloud: $e');
      if (_feeSettings.isEmpty) _initFeeSettings();
    }
    notifyListeners();
  }

  void initialize() {
    if (_feeSettings.isEmpty) _initFeeSettings();
    notifyListeners();
  }

  Future<void> _persistBillStatus(String id, PaymentBillStatus status) async {
    try {
      await _repo.updateBillStatus(id, status);
    } catch (e) {
      debugPrint('persistBillStatus: $e');
    }
  }

  Future<void> _persistBill(PaymentBill bill) async {
    try {
      await _repo.upsertBill(bill);
    } catch (e) {
      debugPrint('persistBill: $e');
    }
  }

  Future<void> _persistBillsByType(PaymentBillType type) async {
    try {
      final subset = _bills.where((b) => b.type == type).toList();
      await _repo.syncBillsByType(type, subset);
    } catch (e) {
      debugPrint('persistBillsByType: $e');
    }
  }

  void _initFeeSettings() {
    final now = DateTime.now();
    for (final type in PaymentBillType.values) {
      _feeSettings[type] = PaymentFeeSetting(
        type: type,
        amountLabel: _defaultAmountFor(type),
        keterangan: _defaultKeteranganFor(type),
        updatedAt: now,
      );
    }
  }

  String _defaultAmountFor(PaymentBillType type) {
    switch (type) {
      case PaymentBillType.iuran:
        return 'Rp 150.000';
      case PaymentBillType.ujianSabuk:
        return 'Rp 250.000';
      case PaymentBillType.kejuaraan:
        return 'Rp 350.000';
      case PaymentBillType.kegiatanLain:
        return 'Rp 125.000';
    }
  }

  String _defaultKeteranganFor(PaymentBillType type) {
    switch (type) {
      case PaymentBillType.iuran:
        return 'Iuran bulanan per atlet';
      case PaymentBillType.ujianSabuk:
        return 'Biaya per peserta ujian kenaikan sabuk';
      case PaymentBillType.kejuaraan:
        return 'Biaya pendaftaran per atlet per event';
      case PaymentBillType.kegiatanLain:
        return 'Seminar, latihan bersama, dll.';
    }
  }

  void setFeeSetting(PaymentBillType type, String amountLabel, String keterangan) {
    _feeSettings[type] = PaymentFeeSetting(
      type: type,
      amountLabel: amountLabel,
      keterangan: keterangan,
      updatedAt: DateTime.now(),
    );
    _repo.saveFeeSetting(type, amountLabel, keterangan);
    notifyListeners();
  }

  String addIuranPlan(DojoIuranPlan plan) {
    _iuranPlans.add(plan);
    _repo.saveIuranPlan(plan);
    if (plan.autoGenerate && plan.isActive) {
      syncRoutineIuranBills(dojoId: plan.dojoId);
    }
    notifyListeners();
    return plan.id;
  }

  void updateIuranPlan(DojoIuranPlan plan) {
    final idx = _iuranPlans.indexWhere((p) => p.id == plan.id);
    if (idx < 0) return;
    final updated = plan.copyWith(updatedAt: DateTime.now());
    _iuranPlans[idx] = updated;
    _repo.updateIuranPlan(updated);
    if (plan.autoGenerate && plan.isActive) {
      syncRoutineIuranBills(dojoId: plan.dojoId);
    }
    notifyListeners();
  }

  void deleteIuranPlan(String planId) {
    _iuranPlans.removeWhere((p) => p.id == planId);
    _repo.deleteIuranPlan(planId);
    notifyListeners();
  }

  void toggleIuranPlanActive(String planId, bool active) {
    final idx = _iuranPlans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _iuranPlans[idx].copyWith(isActive: active, updatedAt: DateTime.now());
    _iuranPlans[idx] = plan;
    if (plan.autoGenerate && active) {
      syncRoutineIuranBills(dojoId: plan.dojoId);
    }
    notifyListeners();
  }

  /// Terbitkan tagihan rutin untuk periode berjalan (dipanggil otomatis & manual).
  void syncRoutineIuranBills({String? dojoId, DateTime? asOf}) {
    final now = asOf ?? DateTime.now();
    for (final plan in _iuranPlans) {
      if (dojoId != null && plan.dojoId != dojoId) continue;
      if (!plan.isActive || !plan.autoGenerate) continue;

      final periodKey = _billingPeriodKey(plan.frequency, now);
      final periodLabel = _billingPeriodLabel(plan.frequency, now);
      final dueDate = _dueDateForPlan(plan, now);
      final athletes = _athletesForPlan(plan);

      for (final athlete in athletes) {
        final billId = 'PAY-PLAN-${plan.id}-${athlete.id}-$periodKey';
        if (_bills.any((b) => b.id == billId)) continue;

        final bill = PaymentBill(
          id: billId,
          type: PaymentBillType.iuran,
          title: '${plan.name} · $periodLabel',
          subtitle: '${plan.targetCategory} · ${athlete.name}',
          amountLabel: plan.amountLabel,
          amountRupiah: plan.amountRupiah,
          dueDateLabel: 'Jatuh tempo: ${PaymentBill.formatDueDate(dueDate)}',
          dueDate: dueDate,
          status: PaymentBillStatus.belumBayar,
          sourceId: plan.id,
          sourceLabel: plan.name,
          athleteId: athlete.id,
          athleteName: athlete.name,
          dojo: plan.dojoName,
          planId: plan.id,
          billingPeriodKey: periodKey,
        );
        _bills.add(bill);
        _persistBill(bill);
      }
    }
    notifyListeners();
  }

  List<({String id, String name})> _athletesForPlan(DojoIuranPlan plan) {
    final roster = _dojoAthletes[plan.dojoId] ?? [];
    return roster
        .where((a) => _matchesTarget(plan.targetCategory, a.categories))
        .map((a) => (id: a.id, name: a.name))
        .toList();
  }

  bool _matchesTarget(String target, List<String> athleteCategories) {
    if (target == 'Semua Atlet') return true;
    return athleteCategories.any(
      (c) => c.toLowerCase() == target.toLowerCase(),
    );
  }

  String _billingPeriodKey(IuranBillingFrequency frequency, DateTime date) {
    if (frequency == IuranBillingFrequency.bulanan) {
      return '${date.year}-${date.month.toString().padLeft(2, '0')}';
    }
    final week = _isoWeekNumber(date);
    return '${date.year}-W${week.toString().padLeft(2, '0')}';
  }

  String _billingPeriodLabel(IuranBillingFrequency frequency, DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    if (frequency == IuranBillingFrequency.bulanan) {
      return '${months[date.month - 1]} ${date.year}';
    }
    return 'Minggu ${_isoWeekNumber(date)} · ${months[date.month - 1]} ${date.year}';
  }

  int _isoWeekNumber(DateTime date) {
    final thursday = date.add(Duration(days: 4 - (date.weekday)));
    final yearStart = DateTime(thursday.year, 1, 1);
    return ((thursday.difference(yearStart).inDays) / 7).ceil();
  }

  DateTime _dueDateForPlan(DojoIuranPlan plan, DateTime reference) {
    if (plan.frequency == IuranBillingFrequency.mingguan) {
      final daysUntilSunday = 7 - reference.weekday;
      return DateTime(reference.year, reference.month, reference.day + daysUntilSunday);
    }
    final day = plan.dueDayOfMonth.clamp(1, 28);
    final lastDay = DateTime(reference.year, reference.month + 1, 0).day;
    final dueDay = day > lastDay ? lastDay : day;
    return DateTime(reference.year, reference.month, dueDay);
  }

  void syncFromBeltExams(List<BeltExamSession> sessions) {
    _bills.removeWhere((b) => b.type == PaymentBillType.ujianSabuk);
    for (final session in sessions) {
      final amount = PaymentBill.parseRupiah(session.biayaUjian);
      final amountLabel = session.biayaUjian;
      final due = _parseDueDate(session.jatuhTempoPembayaran);
      for (final p in session.participants) {
        if (p.result == BeltExamResultStatus.menunggu ||
            session.status == 'Dijadwalkan') {
          _bills.add(_examBill(session, p, amountLabel, amount, due,
              _examBillStatus(session.status, p.result)));
        } else if (session.status == 'Selesai' &&
            p.result == BeltExamResultStatus.lulus) {
          _bills.add(_examBill(session, p, amountLabel, amount, due,
              PaymentBillStatus.lunas));
        } else if (session.status == 'Selesai' &&
            p.result == BeltExamResultStatus.tidakLulus) {
          _bills.add(_examBill(session, p, amountLabel, amount, due,
              PaymentBillStatus.pending));
        }
      }
    }
    _persistBillsByType(PaymentBillType.ujianSabuk);
    notifyListeners();
  }

  PaymentBill _examBill(
    BeltExamSession session,
    BeltExamParticipant p,
    String amountLabel,
    int amount,
    DateTime? due,
    PaymentBillStatus status,
  ) {
    return PaymentBill(
      id: 'PAY-UJS-${session.id}-${p.athleteId}',
      type: PaymentBillType.ujianSabuk,
      title: 'Biaya Ujian Sabuk',
      subtitle: '${session.title} · ${p.athleteName}',
      amountLabel: amountLabel,
      amountRupiah: amount,
      dueDateLabel: 'Batas bayar: ${session.jatuhTempoPembayaran}',
      dueDate: due,
      status: status,
      sourceId: session.id,
      sourceLabel: session.title,
      athleteId: p.athleteId,
      athleteName: p.athleteName,
      dojo: p.dojo,
    );
  }

  DateTime? _parseDueDate(String label) {
    final lower = label.toLowerCase();
    final yearMatch = RegExp(r'20\d{2}').firstMatch(label);
    final year = yearMatch != null ? int.parse(yearMatch.group(0)!) : 2026;
    const monthMap = {
      'januari': 1, 'februari': 2, 'maret': 3, 'april': 4, 'mei': 5,
      'juni': 6, 'juli': 7, 'agustus': 8, 'september': 9,
      'oktober': 10, 'november': 11, 'desember': 12,
    };
    for (final e in monthMap.entries) {
      if (lower.contains(e.key)) {
        final dayMatch = RegExp(r'(\d{1,2})').firstMatch(label);
        final day = dayMatch != null ? int.parse(dayMatch.group(1)!) : 1;
        return DateTime(year, e.value, day);
      }
    }
    return DateTime(year, 6, 30);
  }

  PaymentBillStatus _examBillStatus(
    String sessionStatus,
    BeltExamResultStatus result,
  ) {
    if (sessionStatus == 'Dijadwalkan') return PaymentBillStatus.belumBayar;
    if (result == BeltExamResultStatus.menunggu) {
      return PaymentBillStatus.belumBayar;
    }
    return PaymentBillStatus.pending;
  }

  void syncFromChampionships(List<ChampionshipEvent> events) {
    _bills.removeWhere((b) => b.type == PaymentBillType.kejuaraan);
    for (final event in events) {
      final amount = PaymentBill.parseRupiah(event.biayaPendaftaran);
      final due = _parseDueDate(event.registrationDeadline);
      for (final reg in event.registrations) {
        _bills.add(
          PaymentBill(
            id: 'PAY-EVT-${event.id}-${reg.id}',
            type: PaymentBillType.kejuaraan,
            title: 'Pendaftaran ${event.name}',
            subtitle: '${reg.kategori} · ${reg.athleteName}',
            amountLabel: event.biayaPendaftaran,
            amountRupiah: amount,
            dueDateLabel: 'Batas daftar: ${event.registrationDeadline}',
            dueDate: due,
            status: _registrationBillStatus(reg.status),
            sourceId: event.id,
            sourceLabel: event.name,
            athleteId: reg.athleteId,
            athleteName: reg.athleteName,
            dojo: reg.dojo,
          ),
        );
      }
    }
    _persistBillsByType(PaymentBillType.kejuaraan);
    notifyListeners();
  }

  PaymentBillStatus _registrationBillStatus(String regStatus) {
    switch (regStatus) {
      case 'Terdaftar':
        return PaymentBillStatus.lunas;
      case 'Menunggu Pembayaran':
        return PaymentBillStatus.belumBayar;
      case 'Dibatalkan':
        return PaymentBillStatus.pending;
      default:
        return PaymentBillStatus.pending;
    }
  }

  void upsertRegistrationBill(
    ChampionshipEvent event,
    ChampionshipRegistration reg,
  ) {
    final id = 'PAY-EVT-${event.id}-${reg.id}';
    final amount = PaymentBill.parseRupiah(event.biayaPendaftaran);
    final due = _parseDueDate(event.registrationDeadline);
    final idx = _bills.indexWhere((b) => b.id == id);
    final bill = PaymentBill(
      id: id,
      type: PaymentBillType.kejuaraan,
      title: 'Pendaftaran ${event.name}',
      subtitle: '${reg.kategori} · ${reg.athleteName}',
      amountLabel: event.biayaPendaftaran,
      amountRupiah: amount,
      dueDateLabel: 'Batas daftar: ${event.registrationDeadline}',
      dueDate: due,
      status: _registrationBillStatus(reg.status),
      sourceId: event.id,
      sourceLabel: event.name,
      athleteId: reg.athleteId,
      athleteName: reg.athleteName,
      dojo: reg.dojo,
    );
    if (idx >= 0) {
      _bills[idx] = bill;
    } else {
      _bills.add(bill);
    }
    _persistBill(bill);
    notifyListeners();
  }

  void updateEventBillAmounts(String eventId, String amountLabel) {
    final amount = PaymentBill.parseRupiah(amountLabel);
    for (var i = 0; i < _bills.length; i++) {
      if (_bills[i].type == PaymentBillType.kejuaraan &&
          _bills[i].sourceId == eventId) {
        _bills[i] = _bills[i].copyWith(
          amountLabel: amountLabel,
          amountRupiah: amount,
        );
      }
    }
    for (final b in _bills.where((x) => x.type == PaymentBillType.kejuaraan && x.sourceId == eventId)) {
      _persistBill(b);
    }
    notifyListeners();
  }

  void markPaid(String billId) {
    final idx = _bills.indexWhere((b) => b.id == billId);
    if (idx < 0) return;
    _bills[idx] = _bills[idx].copyWith(status: PaymentBillStatus.lunas);
    _persistBillStatus(billId, PaymentBillStatus.lunas);
    notifyListeners();
  }

  int countUnpaidForSource(PaymentBillType type, String sourceId) =>
      bills.where(
        (b) =>
            b.type == type &&
            b.sourceId == sourceId &&
            b.status.canPay,
      ).length;
}
