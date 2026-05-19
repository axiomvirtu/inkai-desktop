class DojoSummaryDetail {
  final String namaSingkat;
  final String alamat;
  final String telepon;
  final String email;
  final String tahunBerdiri;
  final String ketua;
  final String sekretaris;
  final String bendahara;
  final int totalAtlet;
  final int totalPelatih;
  final int totalPengurus;
  final int jadwalAktif;

  const DojoSummaryDetail({
    required this.namaSingkat,
    required this.alamat,
    required this.telepon,
    required this.email,
    required this.tahunBerdiri,
    required this.ketua,
    required this.sekretaris,
    required this.bendahara,
    required this.totalAtlet,
    required this.totalPelatih,
    required this.totalPengurus,
    required this.jadwalAktif,
  });

  factory DojoSummaryDetail.fromJson(Map<String, dynamic> json) => DojoSummaryDetail(
    namaSingkat: json['namaSingkat'] ?? '',
    alamat: json['alamat'] ?? '',
    telepon: json['telepon'] ?? '',
    email: json['email'] ?? '',
    tahunBerdiri: json['tahunBerdiri'] ?? '',
    ketua: json['ketua'] ?? '',
    sekretaris: json['sekretaris'] ?? '',
    bendahara: json['bendahara'] ?? '',
    totalAtlet: json['totalAtlet'] ?? 0,
    totalPelatih: json['totalPelatih'] ?? 0,
    totalPengurus: json['totalPengurus'] ?? 0,
    jadwalAktif: json['jadwalAktif'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'namaSingkat': namaSingkat,
    'alamat': alamat,
    'telepon': telepon,
    'email': email,
    'tahunBerdiri': tahunBerdiri,
    'ketua': ketua,
    'sekretaris': sekretaris,
    'bendahara': bendahara,
    'totalAtlet': totalAtlet,
    'totalPelatih': totalPelatih,
    'totalPengurus': totalPengurus,
    'jadwalAktif': jadwalAktif,
  };
}

class DojoModel {
  final String id;
  final String name;
  final String kota;
  final String provinsi;
  final String pengurus;
  final int jumlahPelatih;
  final int jumlahAtlet;
  final String status;
  final String imageUrl;
  final String lokasiLabel;
  final DojoSummaryDetail summary;

  const DojoModel({
    required this.id,
    required this.name,
    required this.kota,
    required this.provinsi,
    required this.pengurus,
    required this.jumlahPelatih,
    required this.jumlahAtlet,
    required this.status,
    required this.imageUrl,
    required this.lokasiLabel,
    required this.summary,
  });

  factory DojoModel.fromJson(Map<String, dynamic> json) => DojoModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    kota: json['kota'] ?? '',
    provinsi: json['provinsi'] ?? '',
    pengurus: json['pengurus'] ?? '',
    jumlahPelatih: json['jumlahPelatih'] ?? 0,
    jumlahAtlet: json['jumlahAtlet'] ?? 0,
    status: json['status'] ?? '',
    imageUrl: json['imageUrl'] ?? '',
    lokasiLabel: json['lokasiLabel'] ?? '',
    summary: DojoSummaryDetail.fromJson(json['summary'] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kota': kota,
    'provinsi': provinsi,
    'pengurus': pengurus,
    'jumlahPelatih': jumlahPelatih,
    'jumlahAtlet': jumlahAtlet,
    'status': status,
    'imageUrl': imageUrl,
    'lokasiLabel': lokasiLabel,
    'summary': summary.toJson(),
  };

  bool get isAktif => status == 'Aktif';


  static List<DojoModel> get mockDojos => [];
}
