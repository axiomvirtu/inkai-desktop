import '../../../core/api/api_client.dart';
import '../../../core/config/api_config.dart';
import '../models/championship_model.dart';

class ChampionshipRepository {
  final List<ChampionshipEvent> _events = [];

  List<ChampionshipEvent> get cached => List.unmodifiable(_events);

  ChampionshipRegistration _regFromRow(Map<String, dynamic> r) => ChampionshipRegistration(
    id: r['id'].toString(),
    athleteId: r['athlete_id']?.toString() ?? '',
    athleteName: r['athlete_name'].toString(),
    dojo: r['dojo']?.toString() ?? '',
    kategori: r['kategori']?.toString() ?? '',
    kelas: r['kelas']?.toString() ?? '',
    status: r['status']?.toString() ?? 'Menunggu Pembayaran',
    tanggalDaftar: r['tanggal_daftar']?.toString() ?? '',
  );

  ChampionshipResult _resultFromRow(Map<String, dynamic> r) => ChampionshipResult(
    athleteId: r['athlete_id']?.toString() ?? '',
    athleteName: r['athlete_name'].toString(),
    dojo: r['dojo']?.toString() ?? '',
    kategori: r['kategori']?.toString() ?? '',
    kelas: r['kelas']?.toString() ?? '',
    peringkat: r['peringkat']?.toString() ?? '',
    medali: r['medali']?.toString() ?? '',
  );

  ChampionshipEvent _eventFromRow(Map<String, dynamic> e) {
    final regs = (e['registrations'] as List? ?? [])
        .map((r) => _regFromRow(Map<String, dynamic>.from(r as Map)))
        .toList();
    final results = (e['results'] as List? ?? [])
        .map((r) => _resultFromRow(Map<String, dynamic>.from(r as Map)))
        .toList();
    return ChampionshipEvent(
      id: e['id'].toString(),
      name: e['name'].toString(),
      venue: e['venue']?.toString() ?? '',
      tanggalMulai: e['tanggal_mulai']?.toString() ?? '',
      tanggalSelesai: e['tanggal_selesai']?.toString() ?? '',
      status: e['status']?.toString() ?? 'Dijadwalkan',
      registrationDeadline: e['registration_deadline']?.toString() ?? '',
      biayaPendaftaran: e['biaya_pendaftaran']?.toString() ?? 'Rp 350.000',
      kontakPanitia: e['kontak_panitia']?.toString() ?? '',
      deskripsi: e['deskripsi']?.toString() ?? '',
      pendaftaranDibuka: (e['pendaftaran_dibuka'] as int? ?? 1) == 1,
      registrations: regs,
      results: results,
    );
  }

  Map<String, dynamic> _eventBody(ChampionshipEvent e) => {
    'id': e.id,
    'name': e.name,
    'venue': e.venue,
    'tanggal_mulai': e.tanggalMulai,
    'tanggal_selesai': e.tanggalSelesai,
    'status': e.status,
    'registration_deadline': e.registrationDeadline,
    'biaya_pendaftaran': e.biayaPendaftaran,
    'kontak_panitia': e.kontakPanitia,
    'deskripsi': e.deskripsi,
    'pendaftaran_dibuka': e.pendaftaranDibuka,
  };

  Future<List<ChampionshipEvent>> fetchAll() async {
    final rows = await ApiClient.getList(ApiConfig.championships);
    _events.clear();
    for (final e in rows) {
      _events.add(_eventFromRow(e));
    }
    return cached;
  }

  Future<void> createEvent(ChampionshipEvent event) async {
    final res = await ApiClient.post(ApiConfig.championships, _eventBody(event));
    if (res != null) {
      final id = res['id']?.toString() ?? event.id;
      _events.add(ChampionshipEvent(
        id: id,
        name: event.name,
        venue: event.venue,
        tanggalMulai: event.tanggalMulai,
        tanggalSelesai: event.tanggalSelesai,
        status: event.status,
        registrationDeadline: event.registrationDeadline,
        biayaPendaftaran: event.biayaPendaftaran,
        kontakPanitia: event.kontakPanitia,
        deskripsi: event.deskripsi,
        pendaftaranDibuka: event.pendaftaranDibuka,
        registrations: event.registrations,
        results: event.results,
      ));
    } else {
      _events.add(event);
    }
  }

  Future<void> updateEvent(ChampionshipEvent event) async {
    await ApiClient.put('${ApiConfig.championships}/${event.id}', _eventBody(event));
    final i = _events.indexWhere((e) => e.id == event.id);
    if (i >= 0) _events[i] = event;
  }

  Future<void> deleteEvent(String id) async {
    await ApiClient.delete('${ApiConfig.championships}/$id');
    _events.removeWhere((e) => e.id == id);
  }

  Future<void> addRegistration(String eventId, ChampionshipRegistration reg) async {
    await ApiClient.post('${ApiConfig.championships}/$eventId/registrations', {
      'id': reg.id,
      'athlete_id': reg.athleteId,
      'athlete_name': reg.athleteName,
      'dojo': reg.dojo,
      'kategori': reg.kategori,
      'kelas': reg.kelas,
      'status': reg.status,
      'tanggal_daftar': reg.tanggalDaftar,
    });
    await fetchAll();
  }

  Future<void> updateRegistration(String eventId, ChampionshipRegistration reg) async {
    await ApiClient.put(
      '${ApiConfig.championships}/$eventId/registrations/${reg.id}',
      {
        'athlete_id': reg.athleteId,
        'athlete_name': reg.athleteName,
        'dojo': reg.dojo,
        'kategori': reg.kategori,
        'kelas': reg.kelas,
        'status': reg.status,
        'tanggal_daftar': reg.tanggalDaftar,
      },
    );
    await fetchAll();
  }

  Future<void> deleteRegistration(String eventId, String regId) async {
    await ApiClient.delete('${ApiConfig.championships}/$eventId/registrations/$regId');
    await fetchAll();
  }

  Future<void> addResult(String eventId, ChampionshipResult result) async {
    await ApiClient.post('${ApiConfig.championships}/$eventId/results', {
      'athlete_id': result.athleteId,
      'athlete_name': result.athleteName,
      'dojo': result.dojo,
      'kategori': result.kategori,
      'kelas': result.kelas,
      'peringkat': result.peringkat,
      'medali': result.medali,
    });
    await fetchAll();
  }

  Future<void> deleteResult(String eventId, String resultId) async {
    await ApiClient.delete('${ApiConfig.championships}/$eventId/results/$resultId');
    await fetchAll();
  }
}
