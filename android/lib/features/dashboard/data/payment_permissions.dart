import '../../../core/config/role_features.dart';
import '../models/payment_model.dart';

/// Hak akses pembayaran per role.
/// Pengurus Kabupaten: TIDAK ada akses pembayaran.
/// Pengurus Dojo: kelola iuran & pembayaran dojo.
class PaymentPermissions {
  PaymentPermissions._();

  static const activityFeeTypes = {
    PaymentBillType.ujianSabuk,
    PaymentBillType.kejuaraan,
    PaymentBillType.kegiatanLain,
  };

  static bool canAccessStaffPayment(AppRole role) => role.canManagePayments;

  static bool canManageDojoIuran(AppRole role) =>
      role == AppRole.admin || role == AppRole.pengurusDojo;

  static bool canSetFee(AppRole role, PaymentBillType type) {
    if (role == AppRole.admin) return activityFeeTypes.contains(type);
    return false;
  }

  static bool canManagePaymentList(AppRole role) => role.canManagePayments;

  static bool canMarkPaid(AppRole role) =>
      role == AppRole.admin || role == AppRole.pengurusDojo;

  static List<PaymentBillType> feeTypesForRole(AppRole role) {
    if (role == AppRole.admin) {
      return PaymentBillType.values
          .where((t) => t != PaymentBillType.iuran)
          .toList();
    }
    return [];
  }

  static String inputBiayaTitle(AppRole role) {
    switch (role) {
      case AppRole.pengurusDojo:
        return 'Paket Iuran Dojo';
      case AppRole.admin:
        return 'Input Biaya Kegiatan';
      default:
        return 'Input Biaya';
    }
  }

  static String inputBiayaHint(AppRole role) {
    switch (role) {
      case AppRole.pengurusDojo:
        return 'Buat paket iuran untuk dojo Anda. Tagihan rutin dapat diterbitkan otomatis tiap periode.';
      case AppRole.admin:
        return 'Atur biaya ujian sabuk, kejuaraan, dan kegiatan lainnya';
      default:
        return '';
    }
  }

  static String paymentScreenTitle(AppRole role) {
    switch (role) {
      case AppRole.pengurusDojo:
        return 'Paket & Iuran Dojo';
      case AppRole.admin:
        return 'Iuran & Pembayaran';
      default:
        return 'Iuran & Pembayaran';
    }
  }
}
