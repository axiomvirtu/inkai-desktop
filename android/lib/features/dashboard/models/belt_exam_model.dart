import 'package:flutter/material.dart';

enum BeltExamResultStatus { lulus, tidakLulus, menunggu }

extension BeltExamResultStatusX on BeltExamResultStatus {
  String get label {
    switch (this) {
      case BeltExamResultStatus.lulus:
        return 'Lulus';
      case BeltExamResultStatus.tidakLulus:
        return 'Tidak Lulus';
      case BeltExamResultStatus.menunggu:
        return 'Menunggu';
    }
  }

  Color get color {
    switch (this) {
      case BeltExamResultStatus.lulus:
        return const Color(0xFF27AE60);
      case BeltExamResultStatus.tidakLulus:
        return const Color(0xFFD63031);
      case BeltExamResultStatus.menunggu:
        return const Color(0xFFF39C12);
    }
  }
}

class BeltExamParticipant {
  /// ID baris di database (untuk update/delete via API).
  final String recordId;
  final String athleteId;
  final String athleteName;
  final String dojo;
  final String sabukAwal;
  final String sabukTarget;
  final Color sabukAwalColor;
  final Color sabukTargetColor;
  final BeltExamResultStatus result;
  final bool kenaikan2Tingkat;
  final String? nilaiTeknik;
  final String? catatan;

  const BeltExamParticipant({
    this.recordId = '',
    required this.athleteId,
    required this.athleteName,
    required this.dojo,
    required this.sabukAwal,
    required this.sabukTarget,
    required this.sabukAwalColor,
    required this.sabukTargetColor,
    required this.result,
    this.kenaikan2Tingkat = false,
    this.nilaiTeknik,
    this.catatan,
  });
}

class BeltExamSession {
  final String id;
  final String title;
  final String dojo;
  final String tanggal;
  final String waktu;
  final String pelatih;
  final String status;
  final int totalPeserta;
  final String biayaUjian;
  final String jatuhTempoPembayaran;
  final List<BeltExamParticipant> participants;

  const BeltExamSession({
    required this.id,
    required this.title,
    required this.dojo,
    required this.tanggal,
    required this.waktu,
    required this.pelatih,
    required this.status,
    required this.totalPeserta,
    required this.biayaUjian,
    required this.jatuhTempoPembayaran,
    required this.participants,
  });

  int get lulusCount =>
      participants.where((p) => p.result == BeltExamResultStatus.lulus).length;

  int get kenaikan2Count => participants.where((p) => p.kenaikan2Tingkat).length;

  List<BeltExamParticipant> get doublePromotionParticipants =>
      participants.where((p) => p.kenaikan2Tingkat).toList();

  static final List<BeltExamSession> mockSessions = [];
}
