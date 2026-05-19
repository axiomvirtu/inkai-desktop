import 'package:flutter/material.dart';

class ChampionshipRegistration {
  final String id;
  final String athleteId;
  final String athleteName;
  final String dojo;
  final String kategori;
  final String kelas;
  final String status;
  final String tanggalDaftar;

  const ChampionshipRegistration({
    required this.id,
    required this.athleteId,
    required this.athleteName,
    required this.dojo,
    required this.kategori,
    required this.kelas,
    required this.status,
    required this.tanggalDaftar,
  });

  Color get statusColor {
    switch (status) {
      case 'Terdaftar':
        return const Color(0xFF27AE60);
      case 'Menunggu Pembayaran':
        return const Color(0xFFF39C12);
      case 'Dibatalkan':
        return const Color(0xFFD63031);
      default:
        return const Color(0xFF636E72);
    }
  }
}

class ChampionshipResult {
  final String athleteId;
  final String athleteName;
  final String dojo;
  final String kategori;
  final String kelas;
  final String peringkat;
  final String medali;

  const ChampionshipResult({
    required this.athleteId,
    required this.athleteName,
    required this.dojo,
    required this.kategori,
    required this.kelas,
    required this.peringkat,
    required this.medali,
  });

  Color get medaliColor {
    switch (medali) {
      case 'Emas':
        return const Color(0xFFF1C40F);
      case 'Perak':
        return const Color(0xFFBDC3C7);
      case 'Perunggu':
        return const Color(0xFFCD7F32);
      default:
        return const Color(0xFF636E72);
    }
  }
}

class ChampionshipEvent {
  final String id;
  final String name;
  final String venue;
  final String tanggalMulai;
  final String tanggalSelesai;
  final String status;
  final String registrationDeadline;
  final String biayaPendaftaran;
  final String kontakPanitia;
  final String deskripsi;
  final bool pendaftaranDibuka;
  final List<ChampionshipRegistration> registrations;
  final List<ChampionshipResult> results;

  const ChampionshipEvent({
    required this.id,
    required this.name,
    required this.venue,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.status,
    required this.registrationDeadline,
    required this.biayaPendaftaran,
    required this.kontakPanitia,
    required this.deskripsi,
    required this.pendaftaranDibuka,
    required this.registrations,
    required this.results,
  });

  String get dateRange => '$tanggalMulai – $tanggalSelesai';

  int get terdaftarCount =>
      registrations.where((r) => r.status == 'Terdaftar').length;

  static final List<ChampionshipEvent> mockEvents = [];
}
