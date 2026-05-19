class PengurusProfileDetail {
  final String tempatTanggalLahir;
  final String jenisKelamin;
  final String alamat;
  final String email;
  final String noHp;
  final String periodeJabatan;
  final String tanggungJawab;
  final String kontakDaruratNama;
  final String kontakDaruratHp;

  const PengurusProfileDetail({
    required this.tempatTanggalLahir,
    required this.jenisKelamin,
    required this.alamat,
    required this.email,
    required this.noHp,
    required this.periodeJabatan,
    required this.tanggungJawab,
    required this.kontakDaruratNama,
    required this.kontakDaruratHp,
  });

  factory PengurusProfileDetail.fromJson(Map<String, dynamic> json) => PengurusProfileDetail(
    tempatTanggalLahir: json['tempatTanggalLahir'] ?? '',
    jenisKelamin: json['jenisKelamin'] ?? '',
    alamat: json['alamat'] ?? '',
    email: json['email'] ?? '',
    noHp: json['noHp'] ?? '',
    periodeJabatan: json['periodeJabatan'] ?? '',
    tanggungJawab: json['tanggungJawab'] ?? '',
    kontakDaruratNama: json['kontakDaruratNama'] ?? '',
    kontakDaruratHp: json['kontakDaruratHp'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'tempatTanggalLahir': tempatTanggalLahir,
    'jenisKelamin': jenisKelamin,
    'alamat': alamat,
    'email': email,
    'noHp': noHp,
    'periodeJabatan': periodeJabatan,
    'tanggungJawab': tanggungJawab,
    'kontakDaruratNama': kontakDaruratNama,
    'kontakDaruratHp': kontakDaruratHp,
  };
}

class PengurusModel {
  final String id;
  final String name;
  final String dojo;
  final String jabatan;
  final String tglMasuk;
  final String status;
  final String avatarUrl;
  final PengurusProfileDetail profile;

  const PengurusModel({
    required this.id,
    required this.name,
    required this.dojo,
    required this.jabatan,
    required this.tglMasuk,
    required this.status,
    required this.avatarUrl,
    required this.profile,
  });

  factory PengurusModel.fromJson(Map<String, dynamic> json) => PengurusModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    dojo: json['dojo'] ?? '',
    jabatan: json['jabatan'] ?? '',
    tglMasuk: json['tglMasuk'] ?? '',
    status: json['status'] ?? '',
    avatarUrl: json['avatarUrl'] ?? '',
    profile: PengurusProfileDetail.fromJson(json['profile'] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'dojo': dojo,
    'jabatan': jabatan,
    'tglMasuk': tglMasuk,
    'status': status,
    'avatarUrl': avatarUrl,
    'profile': profile.toJson(),
  };

  bool get isAktif => status == 'Aktif';


  static List<PengurusModel> get mockPengurus => [];
}
