import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/config/api_config.dart';
import '../models/pelatih_model.dart';
import '../../../core/repositories/base_repository.dart';

class PelatihRepository implements BaseRepository<PelatihModel> {
  final List<PelatihModel> _items = [];

  static PelatihProfileDetail _profileFromJson(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) {
      return const PelatihProfileDetail(
        tempatTanggalLahir: '-', jenisKelamin: '-', alamat: '-', email: '-',
        noHp: '-', sertifikasi: '-', pengalaman: '-',
        kontakDaruratNama: '-', kontakDaruratHp: '-',
      );
    }
    try {
      return PelatihProfileDetail.fromJson(json.decode(jsonStr) as Map<String, dynamic>);
    } catch (_) {
      return const PelatihProfileDetail(
        tempatTanggalLahir: '-', jenisKelamin: '-', alamat: '-', email: '-',
        noHp: '-', sertifikasi: '-', pengalaman: '-',
        kontakDaruratNama: '-', kontakDaruratHp: '-',
      );
    }
  }

  PelatihModel _fromRow(Map<String, dynamic> e) => PelatihModel(
    id: e['id'].toString(),
    name: e['name'].toString(),
    dojo: e['dojo_name']?.toString() ?? e['dojo_id']?.toString() ?? '',
    sabuk: e['sabuk']?.toString() ?? 'Hitam',
    sabukLabel: e['sabuk_label']?.toString() ?? 'Hitam',
    sabukColor: Color(e['sabuk_color'] as int? ?? Colors.black.toARGB32()),
    spesialisasi: e['spesialisasi']?.toString() ?? '',
    tglBergabung: e['tgl_bergabung']?.toString() ?? '',
    status: e['status']?.toString() ?? 'Aktif',
    avatarUrl: e['avatar_url']?.toString() ?? '',
    profile: _profileFromJson(e['profile_json']?.toString()),
  );

  Map<String, dynamic> _toBody(PelatihModel item, {String? id, String? dojoId}) => {
    'id': id ?? item.id,
    'dojo_id': dojoId ?? '',
    'name': item.name,
    'dojo_name': item.dojo,
    'sabuk': item.sabuk,
    'sabuk_label': item.sabukLabel,
    'sabuk_color': item.sabukColor.toARGB32(),
    'spesialisasi': item.spesialisasi,
    'tgl_bergabung': item.tglBergabung,
    'status': item.status,
    'avatar_url': item.avatarUrl,
    'profile_json': json.encode(item.profile.toJson()),
  };

  @override
  Future<List<PelatihModel>> getAll() async {
    final rows = await ApiClient.getList(ApiConfig.coaches);
    _items.clear();
    for (final e in rows) {
      _items.add(_fromRow(e));
    }
    return List.unmodifiable(_items);
  }

  @override
  Future<PelatihModel?> getById(String id) async {
    await getAll();
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> create(PelatihModel item) async {
    final dojos = await ApiClient.getList(ApiConfig.dojos);
    String realDojoId = '';
    if (dojos.isNotEmpty) {
      final match = dojos.firstWhere((d) => d['name'].toString().toLowerCase() == item.dojo.toLowerCase(), orElse: () => dojos.first);
      realDojoId = match['id'].toString();
    } else {
      realDojoId = 'dojo-${DateTime.now().millisecondsSinceEpoch}';
      await ApiClient.post(ApiConfig.dojos, {'id': realDojoId, 'name': item.dojo.isNotEmpty ? item.dojo : 'Dojo Utama', 'branch': 'Pengcab Kabupaten', 'address': '-'});
    }

    final res = await ApiClient.post(ApiConfig.coaches, _toBody(item, dojoId: realDojoId));
    if (res != null && res['id'] != null) {
      _items.add(_fromRow({..._toBody(item, id: res['id'].toString(), dojoId: realDojoId), 'id': res['id']}));
    } else {
      _items.add(item);
    }
  }

  Future<void> update(PelatihModel item) async {
    final dojos = await ApiClient.getList(ApiConfig.dojos);
    String realDojoId = '';
    if (dojos.isNotEmpty) {
      final match = dojos.firstWhere((d) => d['name'].toString().toLowerCase() == item.dojo.toLowerCase(), orElse: () => dojos.first);
      realDojoId = match['id'].toString();
    } else {
      realDojoId = 'dojo-${DateTime.now().millisecondsSinceEpoch}';
      await ApiClient.post(ApiConfig.dojos, {'id': realDojoId, 'name': item.dojo.isNotEmpty ? item.dojo : 'Dojo Utama', 'branch': 'Pengcab Kabupaten', 'address': '-'});
    }

    final res = await ApiClient.put('${ApiConfig.coaches}/${item.id}', _toBody(item, dojoId: realDojoId));
    if (res != null && res['success'] == true) {
      final index = _items.indexWhere((e) => e.id == item.id);
      if (index >= 0) _items[index] = item;
    }
  }

  @override
  Future<void> delete(String id) async {
    final ok = await ApiClient.delete('${ApiConfig.coaches}/$id');
    if (ok) _items.removeWhere((item) => item.id == id);
  }
}
