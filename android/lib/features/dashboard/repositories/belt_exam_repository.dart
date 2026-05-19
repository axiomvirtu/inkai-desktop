import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/config/api_config.dart';
import '../models/belt_exam_model.dart';

class BeltExamRepository {
  final List<BeltExamSession> _sessions = [];

  List<BeltExamSession> get cached => List.unmodifiable(_sessions);

  BeltExamParticipant _partFromRow(Map<String, dynamic> p) => BeltExamParticipant(
    recordId: p['id']?.toString() ?? '',
    athleteId: p['athlete_id']?.toString() ?? '',
    athleteName: p['athlete_name'].toString(),
    dojo: p['dojo']?.toString() ?? '',
    sabukAwal: p['sabuk_awal']?.toString() ?? '',
    sabukTarget: p['sabuk_target']?.toString() ?? '',
    sabukAwalColor: Color(p['sabuk_awal_color'] as int? ?? Colors.grey.toARGB32()),
    sabukTargetColor: Color(p['sabuk_target_color'] as int? ?? Colors.yellow.toARGB32()),
    result: _parseResult(p['result']?.toString()),
    kenaikan2Tingkat: (p['kenaikan2_tingkat'] as int? ?? 0) == 1,
    nilaiTeknik: p['nilai_teknik']?.toString(),
    catatan: p['catatan']?.toString(),
  );

  BeltExamResultStatus _parseResult(String? v) {
    switch (v) {
      case 'lulus':
        return BeltExamResultStatus.lulus;
      case 'tidakLulus':
        return BeltExamResultStatus.tidakLulus;
      default:
        return BeltExamResultStatus.menunggu;
    }
  }

  String _resultToApi(BeltExamResultStatus r) {
    switch (r) {
      case BeltExamResultStatus.lulus:
        return 'lulus';
      case BeltExamResultStatus.tidakLulus:
        return 'tidakLulus';
      case BeltExamResultStatus.menunggu:
        return 'menunggu';
    }
  }

  BeltExamSession _sessionFromRow(Map<String, dynamic> s) {
    final parts = (s['participants'] as List? ?? [])
        .map((p) => _partFromRow(Map<String, dynamic>.from(p as Map)))
        .toList();
    return BeltExamSession(
      id: s['id'].toString(),
      title: s['title'].toString(),
      dojo: s['dojo']?.toString() ?? '',
      tanggal: s['tanggal']?.toString() ?? '',
      waktu: s['waktu']?.toString() ?? '',
      pelatih: s['pelatih']?.toString() ?? '',
      status: s['status']?.toString() ?? 'Dijadwalkan',
      totalPeserta: parts.length,
      biayaUjian: s['biaya_ujian']?.toString() ?? 'Rp 250.000',
      jatuhTempoPembayaran: s['jatuh_tempo_pembayaran']?.toString() ?? '',
      participants: parts,
    );
  }

  Map<String, dynamic> _sessionBody(BeltExamSession s) => {
    'id': s.id,
    'title': s.title,
    'dojo': s.dojo,
    'tanggal': s.tanggal,
    'waktu': s.waktu,
    'pelatih': s.pelatih,
    'status': s.status,
    'biaya_ujian': s.biayaUjian,
    'jatuh_tempo_pembayaran': s.jatuhTempoPembayaran,
  };

  Future<List<BeltExamSession>> fetchAll() async {
    final rows = await ApiClient.getList(ApiConfig.beltExams);
    _sessions.clear();
    for (final s in rows) {
      _sessions.add(_sessionFromRow(s));
    }
    return cached;
  }

  Future<void> createSession(BeltExamSession session) async {
    final res = await ApiClient.post(ApiConfig.beltExams, _sessionBody(session));
    if (res != null) {
      await fetchAll();
    } else {
      _sessions.add(session);
    }
  }

  Future<void> updateSession(BeltExamSession session) async {
    await ApiClient.put('${ApiConfig.beltExams}/${session.id}', _sessionBody(session));
    final i = _sessions.indexWhere((s) => s.id == session.id);
    if (i >= 0) _sessions[i] = session;
  }

  Future<void> deleteSession(String id) async {
    await ApiClient.delete('${ApiConfig.beltExams}/$id');
    _sessions.removeWhere((s) => s.id == id);
  }

  Future<void> addParticipant(String sessionId, BeltExamParticipant p) async {
    await ApiClient.post('${ApiConfig.beltExams}/$sessionId/participants', {
      'athlete_id': p.athleteId,
      'athlete_name': p.athleteName,
      'dojo': p.dojo,
      'sabuk_awal': p.sabukAwal,
      'sabuk_target': p.sabukTarget,
      'sabuk_awal_color': p.sabukAwalColor.toARGB32(),
      'sabuk_target_color': p.sabukTargetColor.toARGB32(),
      'result': _resultToApi(p.result),
      'kenaikan2_tingkat': p.kenaikan2Tingkat,
      'nilai_teknik': p.nilaiTeknik,
      'catatan': p.catatan,
    });
    await fetchAll();
  }

  Future<void> updateParticipant(String sessionId, BeltExamParticipant p) async {
    final partId = p.recordId;
    if (partId.isEmpty) return;
    await ApiClient.put('${ApiConfig.beltExams}/$sessionId/participants/$partId', {
      'athlete_id': p.athleteId,
      'athlete_name': p.athleteName,
      'dojo': p.dojo,
      'sabuk_awal': p.sabukAwal,
      'sabuk_target': p.sabukTarget,
      'sabuk_awal_color': p.sabukAwalColor.toARGB32(),
      'sabuk_target_color': p.sabukTargetColor.toARGB32(),
      'result': _resultToApi(p.result),
      'kenaikan2_tingkat': p.kenaikan2Tingkat,
      'nilai_teknik': p.nilaiTeknik,
      'catatan': p.catatan,
    });
    await fetchAll();
  }

  Future<void> deleteParticipant(String sessionId, String partId) async {
    await ApiClient.delete('${ApiConfig.beltExams}/$sessionId/participants/$partId');
    await fetchAll();
  }
}
