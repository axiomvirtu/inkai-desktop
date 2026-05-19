import 'package:flutter/material.dart';

class AthleteProfileDetail {
  final String tempatTanggalLahir;
  final String jenisKelamin;
  final String golonganDarah;
  final String alamat;
  final String email;
  final String noHp;
  final String sekolah;
  final String ayah;
  final String ibu;
  final String emailOrtu;
  final String kontakDaruratNama;
  final String kontakDaruratHubungan;
  final String kontakDaruratHp;
  final String alergi;
  final String riwayatCedera;

  const AthleteProfileDetail({
    required this.tempatTanggalLahir,
    required this.jenisKelamin,
    required this.golonganDarah,
    required this.alamat,
    required this.email,
    required this.noHp,
    required this.sekolah,
    required this.ayah,
    required this.ibu,
    required this.emailOrtu,
    required this.kontakDaruratNama,
    required this.kontakDaruratHubungan,
    required this.kontakDaruratHp,
    required this.alergi,
    required this.riwayatCedera,
  });

  factory AthleteProfileDetail.fromJson(Map<String, dynamic> json) => AthleteProfileDetail(
    tempatTanggalLahir: json['tempatTanggalLahir'] ?? '',
    jenisKelamin: json['jenisKelamin'] ?? '',
    golonganDarah: json['golonganDarah'] ?? '',
    alamat: json['alamat'] ?? '',
    email: json['email'] ?? '',
    noHp: json['noHp'] ?? '',
    sekolah: json['sekolah'] ?? '',
    ayah: json['ayah'] ?? '',
    ibu: json['ibu'] ?? '',
    emailOrtu: json['emailOrtu'] ?? '',
    kontakDaruratNama: json['kontakDaruratNama'] ?? '',
    kontakDaruratHubungan: json['kontakDaruratHubungan'] ?? '',
    kontakDaruratHp: json['kontakDaruratHp'] ?? '',
    alergi: json['alergi'] ?? '',
    riwayatCedera: json['riwayatCedera'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'tempatTanggalLahir': tempatTanggalLahir,
    'jenisKelamin': jenisKelamin,
    'golonganDarah': golonganDarah,
    'alamat': alamat,
    'email': email,
    'noHp': noHp,
    'sekolah': sekolah,
    'ayah': ayah,
    'ibu': ibu,
    'emailOrtu': emailOrtu,
    'kontakDaruratNama': kontakDaruratNama,
    'kontakDaruratHubungan': kontakDaruratHubungan,
    'kontakDaruratHp': kontakDaruratHp,
    'alergi': alergi,
    'riwayatCedera': riwayatCedera,
  };
}

class AthleteModel {
  final String id;
  final String name;
  final String dojo;
  final String sabuk;
  final String sabukLabel;
  final Color sabukColor;
  final String pelatih;
  final String tglMasuk;
  final String status;
  final String avatarUrl;
  final AthleteProfileDetail profile;

  const AthleteModel({
    required this.id,
    required this.name,
    required this.dojo,
    required this.sabuk,
    required this.sabukLabel,
    required this.sabukColor,
    required this.pelatih,
    required this.tglMasuk,
    required this.status,
    required this.avatarUrl,
    required this.profile,
  });

  factory AthleteModel.fromJson(Map<String, dynamic> json) => AthleteModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    dojo: json['dojo'] ?? '',
    sabuk: json['sabuk'] ?? '',
    sabukLabel: json['sabukLabel'] ?? '',
    sabukColor: Color(json['sabukColor'] as int? ?? Colors.grey.toARGB32()),
    pelatih: json['pelatih'] ?? '',
    tglMasuk: json['tglMasuk'] ?? '',
    status: json['status'] ?? '',
    avatarUrl: json['avatarUrl'] ?? '',
    profile: AthleteProfileDetail.fromJson(json['profile'] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'dojo': dojo,
    'sabuk': sabuk,
    'sabukLabel': sabukLabel,
    'sabukColor': sabukColor.toARGB32(),
    'pelatih': pelatih,
    'tglMasuk': tglMasuk,
    'status': status,
    'avatarUrl': avatarUrl,
    'profile': profile.toJson(),
  };

  static List<AthleteModel> get mockAthletes => [];
}
