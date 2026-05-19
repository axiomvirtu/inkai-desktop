import '../config/role_features.dart';
import '../../features/dashboard/models/payment_model.dart';

/// Navigasi antar menu di [MainNavigationShell] (sidebar / bottom nav).
class DashboardNavigation {
  DashboardNavigation._();

  static void Function(MenuId menuId, {PaymentListFilter? paymentFilter})?
      onNavigate;

  static void goToPayment({PaymentListFilter? filter}) {
    onNavigate?.call(MenuId.iuranPembayaran, paymentFilter: filter);
  }

  static void goToUjianSabukPayment(String sessionId) {
    goToPayment(
      filter: PaymentListFilter(
        type: PaymentBillType.ujianSabuk,
        sourceId: sessionId,
      ),
    );
  }

  static void goToKejuaraanPayment(String eventId, {String? athleteId}) {
    goToPayment(
      filter: PaymentListFilter(
        type: PaymentBillType.kejuaraan,
        sourceId: eventId,
        athleteId: athleteId,
      ),
    );
  }
}
