import 'package:flutter/material.dart';

class PelatihProfileDetail {
  final String tempatTanggalLahir;
  final String jenisKelamin;
  final String alamat;
  final String email;
  final String noHp;
  final String sertifikasi;
  final String pengalaman;
  final String kontakDaruratNama;
  final String kontakDaruratHp;

  const PelatihProfileDetail({
    required this.tempatTanggalLahir,
    required this.jenisKelamin,
    required this.alamat,
    required this.email,
    required this.noHp,
    required this.sertifikasi,
    required this.pengalaman,
    required this.kontakDaruratNama,
    required this.kontakDaruratHp,
  });

  factory PelatihProfileDetail.fromJson(Map<String, dynamic> json) => PelatihProfileDetail(
    tempatTanggalLahir: json['tempatTanggalLahir'] ?? '',
    jenisKelamin: json['jenisKelamin'] ?? '',
    alamat: json['alamat'] ?? '',
    email: json['email'] ?? '',
    noHp: json['noHp'] ?? '',
    sertifikasi: json['sertifikasi'] ?? '',
    pengalaman: json['pengalaman'] ?? '',
    kontakDaruratNama: json['kontakDaruratNama'] ?? '',
    kontakDaruratHp: json['kontakDaruratHp'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'tempatTanggalLahir': tempatTanggalLahir,
    'jenisKelamin': jenisKelamin,
    'alamat': alamat,
    'email': email,
    'noHp': noHp,
    'sertifikasi': sertifikasi,
    'pengalaman': pengalaman,
    'kontakDaruratNama': kontakDaruratNama,
    'kontakDaruratHp': kontakDaruratHp,
  };
}

class PelatihModel {
  final String id;
  final String name;
  final String dojo;
  final String sabuk;
  final String sabukLabel;
  final Color sabukColor;
  final String spesialisasi;
  final String tglBergabung;
  final String status;
  final String avatarUrl;
  final PelatihProfileDetail profile;

  const PelatihModel({
    required this.id,
    required this.name,
    required this.dojo,
    required this.sabuk,
    required this.sabukLabel,
    required this.sabukColor,
    required this.spesialisasi,
    required this.tglBergabung,
    required this.status,
    required this.avatarUrl,
    required this.profile,
  });

  factory PelatihModel.fromJson(Map<String, dynamic> json) => PelatihModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    dojo: json['dojo'] ?? '',
    sabuk: json['sabuk'] ?? '',
    sabukLabel: json['sabukLabel'] ?? '',
    sabukColor: Color(json['sabukColor'] as int? ?? Colors.grey.toARGB32()),
    spesialisasi: json['spesialisasi'] ?? '',
    tglBergabung: json['tglBergabung'] ?? '',
    status: json['status'] ?? '',
    avatarUrl: json['avatarUrl'] ?? '',
    profile: PelatihProfileDetail.fromJson(json['profile'] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'dojo': dojo,
    'sabuk': sabuk,
    'sabukLabel': sabukLabel,
    'sabukColor': sabukColor.toARGB32(),
    'spesialisasi': spesialisasi,
    'tglBergabung': tglBergabung,
    'status': status,
    'avatarUrl': avatarUrl,
    'profile': profile.toJson(),
  };


  static List<PelatihModel> get mockPelatih => [];
}
