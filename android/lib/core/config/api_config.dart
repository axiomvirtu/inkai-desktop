/// URL API Cloudflare Workers (folder `api/`).
class ApiConfig {
  static const String baseUrl = 'https://inkai-api.sneppec97.workers.dev';

  // Versi lokal aplikasi Anda saat ini. Naikkan ini jika membuat APK baru.
  static const String currentAppVersion = '1.0.0';
  static const String appVersionInfo = '$baseUrl/api/app-version';

  static const String dojos = '$baseUrl/api/dojos';
  static const String athletes = '$baseUrl/api/athletes';
  static const String coaches = '$baseUrl/api/coaches';
  static const String pengurus = '$baseUrl/api/pengurus';
  static const String championships = '$baseUrl/api/championships';
  static const String beltExams = '$baseUrl/api/belt-exams';
  static const String schedules = '$baseUrl/api/schedules';
  static const String paymentBills = '$baseUrl/api/payments/bills';
  static const String paymentFeeSettings = '$baseUrl/api/payments/fee-settings';
  static const String paymentIuranPlans = '$baseUrl/api/payments/iuran-plans';
  static const String parentChildren = '$baseUrl/api/parent-children';
  static const String authLogin = '$baseUrl/api/auth/login';
  static const String authLogout = '$baseUrl/api/auth/logout';
  static const String authMe = '$baseUrl/api/auth/me';
  static const String authRegister = '$baseUrl/api/auth/register';
  static const String registrationStatus = '$baseUrl/api/auth/registration-status';
  static const String users = '$baseUrl/api/users';
  static const String usersCreatableRoles = '$baseUrl/api/users/creatable-roles';
  static String paymentBillStatus(String id) => '$paymentBills/$id/status';
  static String paymentBillsSyncByType = '$paymentBills/sync-by-type';
  
  static const String upload = '$baseUrl/api/upload';

  /// Portal admin privat (kelola user) — butuh kode ADMIN_PORTAL_KEY
  static const String adminPortal = '$baseUrl/portal';
}
