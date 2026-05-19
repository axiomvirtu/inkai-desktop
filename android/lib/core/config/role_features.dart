/// Pemetaan fitur per role — INKAI Kabupaten Pasuruan
enum AppRole {
  admin,
  pengurusKabupaten,
  pengurusDojo,
  pelatih,
  orangTua,
}

extension AppRoleExtension on AppRole {
  String get label {
    switch (this) {
      case AppRole.admin:
        return 'Admin';
      case AppRole.pengurusKabupaten:
        return 'Pengurus Kabupaten';
      case AppRole.pengurusDojo:
        return 'Pengurus Dojo';
      case AppRole.pelatih:
        return 'Pelatih';
      case AppRole.orangTua:
        return 'Orang Tua / Wali';
    }
  }

  /// Label untuk layar login (harus cocok dengan API)
  String get loginLabel => label;

  String get apiRole {
    switch (this) {
      case AppRole.admin:
        return 'admin';
      case AppRole.pengurusKabupaten:
        return 'pengurus_kabupaten';
      case AppRole.pengurusDojo:
        return 'pengurus_dojo';
      case AppRole.pelatih:
        return 'pelatih';
      case AppRole.orangTua:
        return 'orang_tua';
    }
  }
}

extension AppRoleHelpers on AppRole {
  bool get isPengurus =>
      this == AppRole.pengurusKabupaten || this == AppRole.pengurusDojo;

  bool get canManagePayments =>
      this == AppRole.admin || this == AppRole.pengurusDojo;

  bool get canManageUsers =>
      this == AppRole.admin;
}

enum FeatureStatus { done, partial, planned }

enum MenuId {
  dashboard,
  atlet,
  dojo,
  pelatih,
  pengurus,
  jadwalAbsensi,
  ujianSabuk,
  eventKejuaraan,
  iuranPembayaran,
  laporan,
  pengaturan,
  manajemenUser,
  parentBeranda,
  parentProgress,
  parentPembayaran,
  parentJadwal,
  parentNotifikasi,
  kirimNotifikasi,
}

class RoleFeatures {
  RoleFeatures._();

  static const _staffAndPengurus = {
    AppRole.admin,
    AppRole.pengurusKabupaten,
    AppRole.pengurusDojo,
    AppRole.pelatih,
  };

  static const _pengurusKabupatenMenus = {
    AppRole.admin,
    AppRole.pengurusKabupaten,
    AppRole.pengurusDojo,
  };

  static const Map<MenuId, Set<AppRole>> menuAccess = {
    MenuId.dashboard: _staffAndPengurus,
    MenuId.atlet: _staffAndPengurus,
    MenuId.dojo: _pengurusKabupatenMenus,
    MenuId.pelatih: {AppRole.admin, AppRole.pengurusKabupaten},
    MenuId.pengurus: {AppRole.admin, AppRole.pengurusKabupaten},
    MenuId.jadwalAbsensi: _staffAndPengurus,
    MenuId.ujianSabuk: _staffAndPengurus,
    MenuId.eventKejuaraan: _pengurusKabupatenMenus,
  // Pembayaran: hanya admin & pengurus DOJO (bukan kabupaten)
    MenuId.iuranPembayaran: {AppRole.admin, AppRole.pengurusDojo},
    MenuId.laporan: _pengurusKabupatenMenus,
    MenuId.pengaturan: _pengurusKabupatenMenus,
    MenuId.manajemenUser: {
      AppRole.admin,
    },
    MenuId.parentBeranda: {AppRole.orangTua},
    MenuId.parentProgress: {AppRole.orangTua},
    MenuId.parentPembayaran: {AppRole.orangTua},
    MenuId.parentJadwal: {AppRole.orangTua},
    MenuId.parentNotifikasi: {AppRole.orangTua},
    MenuId.kirimNotifikasi: {AppRole.admin, AppRole.pengurusKabupaten, AppRole.pengurusDojo},
  };

  static const Map<MenuId, FeatureStatus> menuImplementation = {
    MenuId.dashboard: FeatureStatus.partial,
    MenuId.atlet: FeatureStatus.done,
    MenuId.dojo: FeatureStatus.done,
    MenuId.pelatih: FeatureStatus.done,
    MenuId.pengurus: FeatureStatus.done,
    MenuId.jadwalAbsensi: FeatureStatus.partial,
    MenuId.ujianSabuk: FeatureStatus.partial,
    MenuId.eventKejuaraan: FeatureStatus.partial,
    MenuId.iuranPembayaran: FeatureStatus.done,
    MenuId.laporan: FeatureStatus.partial,
    MenuId.pengaturan: FeatureStatus.partial,
    MenuId.manajemenUser: FeatureStatus.partial,
    MenuId.parentBeranda: FeatureStatus.partial,
    MenuId.parentProgress: FeatureStatus.planned,
    MenuId.parentPembayaran: FeatureStatus.partial,
    MenuId.parentJadwal: FeatureStatus.partial,
    MenuId.parentNotifikasi: FeatureStatus.planned,
    MenuId.kirimNotifikasi: FeatureStatus.done,
  };

  static const Map<AppRole, String> homeRoute = {
    AppRole.admin: '/dashboard',
    AppRole.pengurusKabupaten: '/dashboard',
    AppRole.pengurusDojo: '/dashboard',
    AppRole.pelatih: '/dashboard',
    AppRole.orangTua: '/dashboard',
  };

  static bool canAccess(MenuId menu, AppRole role) =>
      menuAccess[menu]?.contains(role) ?? false;
}
