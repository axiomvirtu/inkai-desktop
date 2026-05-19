import 'dart:convert';
import '../../../core/api/api_client.dart';
import '../../../core/config/api_config.dart';
import '../models/pengurus_model.dart';
import '../../../core/repositories/base_repository.dart';

class PengurusRepository implements BaseRepository<PengurusModel> {
  final List<PengurusModel> _items = [];

  static PengurusProfileDetail _profileFromJson(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) {
      return const PengurusProfileDetail(
        tempatTanggalLahir: '-', jenisKelamin: '-', alamat: '-', email: '-',
        noHp: '-', periodeJabatan: '-', tanggungJawab: '-',
        kontakDaruratNama: '-', kontakDaruratHp: '-',
      );
    }
    try {
      return PengurusProfileDetail.fromJson(json.decode(jsonStr) as Map<String, dynamic>);
    } catch (_) {
      return const PengurusProfileDetail(
        tempatTanggalLahir: '-', jenisKelamin: '-', alamat: '-', email: '-',
        noHp: '-', periodeJabatan: '-', tanggungJawab: '-',
        kontakDaruratNama: '-', kontakDaruratHp: '-',
      );
    }
  }

  PengurusModel _fromRow(Map<String, dynamic> e) => PengurusModel(
    id: e['id'].toString(),
    name: e['name'].toString(),
    dojo: e['dojo_name']?.toString() ?? '',
    jabatan: e['jabatan']?.toString() ?? '',
    tglMasuk: e['tgl_masuk']?.toString() ?? '',
    status: e['status']?.toString() ?? 'Aktif',
    avatarUrl: e['avatar_url']?.toString() ?? '',
    profile: _profileFromJson(e['profile_json']?.toString()),
  );

  Map<String, dynamic> _toBody(PengurusModel item, {String? id, String? dojoId}) => {
    'id': id ?? item.id,
    'dojo_id': dojoId ?? '',
    'name': item.name,
    'dojo_name': item.dojo,
    'jabatan': item.jabatan,
    'tgl_masuk': item.tglMasuk,
    'status': item.status,
    'avatar_url': item.avatarUrl,
    'profile_json': json.encode(item.profile.toJson()),
  };

  @override
  Future<List<PengurusModel>> getAll() async {
    final rows = await ApiClient.getList(ApiConfig.pengurus);
    _items.clear();
    for (final e in rows) {
      _items.add(_fromRow(e));
    }
    return List.unmodifiable(_items);
  }

  @override
  Future<PengurusModel?> getById(String id) async {
    await getAll();
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> create(PengurusModel item) async {
    final dojos = await ApiClient.getList(ApiConfig.dojos);
    String realDojoId = '';
    if (dojos.isNotEmpty) {
      final match = dojos.firstWhere((d) => d['name'].toString().toLowerCase() == item.dojo.toLowerCase(), orElse: () => dojos.first);
      realDojoId = match['id'].toString();
    } else {
      realDojoId = 'dojo-${DateTime.now().millisecondsSinceEpoch}';
      await ApiClient.post(ApiConfig.dojos, {'id': realDojoId, 'name': item.dojo.isNotEmpty ? item.dojo : 'Dojo Utama', 'branch': 'Pengcab Kabupaten', 'address': '-'});
    }

    final res = await ApiClient.post(ApiConfig.pengurus, _toBody(item, dojoId: realDojoId));
    if (res != null && res['id'] != null) {
      _items.add(_fromRow({..._toBody(item, id: res['id'].toString(), dojoId: realDojoId), 'id': res['id']}));
    } else {
      _items.add(item);
    }
  }

  Future<void> update(PengurusModel item) async {
    final dojos = await ApiClient.getList(ApiConfig.dojos);
    String realDojoId = '';
    if (dojos.isNotEmpty) {
      final match = dojos.firstWhere((d) => d['name'].toString().toLowerCase() == item.dojo.toLowerCase(), orElse: () => dojos.first);
      realDojoId = match['id'].toString();
    } else {
      realDojoId = 'dojo-${DateTime.now().millisecondsSinceEpoch}';
      await ApiClient.post(ApiConfig.dojos, {'id': realDojoId, 'name': item.dojo.isNotEmpty ? item.dojo : 'Dojo Utama', 'branch': 'Pengcab Kabupaten', 'address': '-'});
    }

    final res = await ApiClient.put('${ApiConfig.pengurus}/${item.id}', _toBody(item, dojoId: realDojoId));
    if (res != null && res['success'] == true) {
      final index = _items.indexWhere((e) => e.id == item.id);
      if (index >= 0) _items[index] = item;
    }
  }

  @override
  Future<void> delete(String id) async {
    final ok = await ApiClient.delete('${ApiConfig.pengurus}/$id');
    if (ok) _items.removeWhere((item) => item.id == id);
  }
}
