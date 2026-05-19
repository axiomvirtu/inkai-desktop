import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum PaymentBillType { iuran, ujianSabuk, kejuaraan, kegiatanLain }

enum PaymentBillStatus { belumBayar, pending, lunas }

extension PaymentBillTypeX on PaymentBillType {
  String get label {
    switch (this) {
      case PaymentBillType.iuran:
        return 'Iuran';
      case PaymentBillType.ujianSabuk:
        return 'Ujian Sabuk';
      case PaymentBillType.kejuaraan:
        return 'Kejuaraan';
      case PaymentBillType.kegiatanLain:
        return 'Kegiatan Lain';
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentBillType.iuran:
        return Icons.payments_outlined;
      case PaymentBillType.ujianSabuk:
        return Icons.military_tech_outlined;
      case PaymentBillType.kejuaraan:
        return Icons.emoji_events_outlined;
      case PaymentBillType.kegiatanLain:
        return Icons.event_outlined;
    }
  }

  bool get isActivityDeadline =>
      this == PaymentBillType.ujianSabuk ||
      this == PaymentBillType.kejuaraan ||
      this == PaymentBillType.kegiatanLain;
}

extension PaymentBillStatusX on PaymentBillStatus {
  String get label {
    switch (this) {
      case PaymentBillStatus.belumBayar:
        return 'Belum Bayar';
      case PaymentBillStatus.pending:
        return 'Pending';
      case PaymentBillStatus.lunas:
        return 'Lunas';
    }
  }

  Color get color {
    switch (this) {
      case PaymentBillStatus.belumBayar:
        return AppColors.warning;
      case PaymentBillStatus.pending:
        return AppColors.info;
      case PaymentBillStatus.lunas:
        return AppColors.success;
    }
  }

  bool get canPay =>
      this == PaymentBillStatus.belumBayar ||
      this == PaymentBillStatus.pending;
}

/// Filter saat navigasi dari halaman Ujian Sabuk / Event Kejuaraan.
class PaymentListFilter {
  final PaymentBillType? type;
  final String? sourceId;
  final String? athleteId;

  const PaymentListFilter({this.type, this.sourceId, this.athleteId});
}

/// Frekuensi penagihan rutin paket iuran dojo.
enum IuranBillingFrequency { bulanan, mingguan }

extension IuranBillingFrequencyX on IuranBillingFrequency {
  String get label {
    switch (this) {
      case IuranBillingFrequency.bulanan:
        return 'Bulanan';
      case IuranBillingFrequency.mingguan:
        return 'Mingguan';
    }
  }
}

/// Kategori target atlet (pengurus dapat mengetik manual atau memilih preset).
const iuranTargetCategoryPresets = [
  'Semua Atlet',
  'Kyu Dasar (Putih–Kuning)',
  'Kyu Menengah (Hijau–Cokelat)',
  'Kelas Pagi',
  'Kelas Sore',
  'Kelas Kompetisi',
];

/// Paket iuran buatan pengurus dojo — tagihan rutin diterbitkan otomatis.
class DojoIuranPlan {
  final String id;
  final String dojoId;
  final String dojoName;
  final String name;
  final String targetCategory;
  final IuranBillingFrequency frequency;
  final String amountLabel;
  final String keterangan;
  final bool autoGenerate;
  final bool isActive;
  /// Tanggal jatuh tempo tiap periode (1–28, untuk bulanan).
  final int dueDayOfMonth;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DojoIuranPlan({
    required this.id,
    required this.dojoId,
    required this.dojoName,
    required this.name,
    required this.targetCategory,
    required this.frequency,
    required this.amountLabel,
    required this.keterangan,
    required this.autoGenerate,
    required this.isActive,
    required this.dueDayOfMonth,
    required this.createdAt,
    required this.updatedAt,
  });

  int get amountRupiah => PaymentBill.parseRupiah(amountLabel);

  DojoIuranPlan copyWith({
    String? name,
    String? targetCategory,
    IuranBillingFrequency? frequency,
    String? amountLabel,
    String? keterangan,
    bool? autoGenerate,
    bool? isActive,
    int? dueDayOfMonth,
    DateTime? updatedAt,
  }) {
    return DojoIuranPlan(
      id: id,
      dojoId: dojoId,
      dojoName: dojoName,
      name: name ?? this.name,
      targetCategory: targetCategory ?? this.targetCategory,
      frequency: frequency ?? this.frequency,
      amountLabel: amountLabel ?? this.amountLabel,
      keterangan: keterangan ?? this.keterangan,
      autoGenerate: autoGenerate ?? this.autoGenerate,
      isActive: isActive ?? this.isActive,
      dueDayOfMonth: dueDayOfMonth ?? this.dueDayOfMonth,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Pengaturan biaya default per jenis (diinput admin untuk kegiatan).
class PaymentFeeSetting {
  final PaymentBillType type;
  String amountLabel;
  String keterangan;
  DateTime updatedAt;

  PaymentFeeSetting({
    required this.type,
    required this.amountLabel,
    required this.keterangan,
    required this.updatedAt,
  });
}

/// Notifikasi untuk portal orang tua.
class ParentPaymentAlert {
  final String id;
  final ParentPaymentAlertKind kind;
  final String title;
  final String message;
  final String? amountLabel;
  final String? deadlineLabel;
  final PaymentBill? bill;

  const ParentPaymentAlert({
    required this.id,
    required this.kind,
    required this.title,
    required this.message,
    this.amountLabel,
    this.deadlineLabel,
    this.bill,
  });
}

enum ParentPaymentAlertKind {
  pembayaranWajib,
  keterlambatanIuran,
  batasWaktuKegiatan,
}

extension ParentPaymentAlertKindX on ParentPaymentAlertKind {
  Color get color {
    switch (this) {
      case ParentPaymentAlertKind.pembayaranWajib:
        return AppColors.info;
      case ParentPaymentAlertKind.keterlambatanIuran:
        return AppColors.error;
      case ParentPaymentAlertKind.batasWaktuKegiatan:
        return AppColors.warning;
    }
  }

  IconData get icon {
    switch (this) {
      case ParentPaymentAlertKind.pembayaranWajib:
        return Icons.notifications_active_outlined;
      case ParentPaymentAlertKind.keterlambatanIuran:
        return Icons.warning_amber_rounded;
      case ParentPaymentAlertKind.batasWaktuKegiatan:
        return Icons.schedule_outlined;
    }
  }
}

class PaymentBill {
  final String id;
  final PaymentBillType type;
  final String title;
  final String subtitle;
  final String amountLabel;
  final int amountRupiah;
  final String dueDateLabel;
  final DateTime? dueDate;
  final PaymentBillStatus status;
  final String? sourceId;
  final String? sourceLabel;
  final String? athleteId;
  final String? athleteName;
  final String? dojo;
  final String? planId;
  final String? billingPeriodKey;

  const PaymentBill({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amountLabel,
    required this.amountRupiah,
    required this.dueDateLabel,
    this.dueDate,
    required this.status,
    this.sourceId,
    this.sourceLabel,
    this.athleteId,
    this.athleteName,
    this.dojo,
    this.planId,
    this.billingPeriodKey,
  });

  bool get isOverdue =>
      dueDate != null &&
      status.canPay &&
      dueDate!.isBefore(DateTime.now());

  bool get isDeadlineSoon {
    if (dueDate == null || isOverdue || !status.canPay) return false;
    return dueDate!.difference(DateTime.now()).inDays <= 7;
  }

  int? get daysUntilDue {
    if (dueDate == null) return null;
    return dueDate!.difference(DateTime.now()).inDays;
  }

  PaymentBill copyWith({
    PaymentBillStatus? status,
    String? amountLabel,
    int? amountRupiah,
    String? dueDateLabel,
    DateTime? dueDate,
  }) {
    return PaymentBill(
      id: id,
      type: type,
      title: title,
      subtitle: subtitle,
      amountLabel: amountLabel ?? this.amountLabel,
      amountRupiah: amountRupiah ?? this.amountRupiah,
      dueDateLabel: dueDateLabel ?? this.dueDateLabel,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      sourceId: sourceId,
      sourceLabel: sourceLabel,
      athleteId: athleteId,
      athleteName: athleteName,
      dojo: dojo,
      planId: planId,
      billingPeriodKey: billingPeriodKey,
    );
  }

  static String formatRupiah(int amount) {
    final s = amount.toString();
    final buf = StringBuffer('Rp ');
    for (var i = 0; i < s.length; i++) {
      final pos = s.length - i;
      buf.write(s[i]);
      if (pos > 1 && pos % 3 == 1) buf.write('.');
    }
    return buf.toString();
  }

  static int parseRupiah(String label) {
    final digits = label.replaceAll(RegExp(r'[^\d]'), '');
    return int.tryParse(digits) ?? 0;
  }

  static String formatDueDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

const parentChildAthleteIds = <String, String>{};

/// Tagihan iuran bulanan yang sama (periode) digabung untuk beberapa anak.
class ParentIuranBundle {
  final String title;
  final int amountPerChild;
  final List<PaymentBill> childBills;

  const ParentIuranBundle({
    required this.title,
    required this.amountPerChild,
    required this.childBills,
  });

  int get childCount => childBills.length;

  int totalForChildCount(int count) =>
      amountPerChild * count.clamp(0, childCount);

  List<PaymentBill> billsForChildCount(int count) =>
      childBills.take(count.clamp(0, childCount)).toList();

  bool get hasOverdue =>
      childBills.any((b) => b.isOverdue);
}
