import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/api_config.dart';
import '../models/athlete_model.dart';
import '../../../core/api/api_client.dart';
import '../../../core/repositories/base_repository.dart';

class AthleteRepository implements BaseRepository<AthleteModel> {
  final List<AthleteModel> _items = [];

  static AthleteProfileDetail _profileFromJson(String? jsonStr, String? defaultBirthDate, String? defaultGender) {
    if (jsonStr == null || jsonStr.isEmpty) {
      return AthleteProfileDetail(
        tempatTanggalLahir: defaultBirthDate ?? '-', jenisKelamin: defaultGender ?? '-', golonganDarah: '-',
        alamat: '-', email: '-', noHp: '-', sekolah: '-', ayah: '-', ibu: '-', emailOrtu: '-',
        kontakDaruratNama: '-', kontakDaruratHubungan: '-', kontakDaruratHp: '-', alergi: '-', riwayatCedera: '-',
      );
    }
    try {
      final parsed = AthleteProfileDetail.fromJson(json.decode(jsonStr) as Map<String, dynamic>);
      return AthleteProfileDetail(
        tempatTanggalLahir: parsed.tempatTanggalLahir.isNotEmpty ? parsed.tempatTanggalLahir : (defaultBirthDate ?? '-'),
        jenisKelamin: parsed.jenisKelamin.isNotEmpty ? parsed.jenisKelamin : (defaultGender ?? '-'),
        golonganDarah: parsed.golonganDarah, alamat: parsed.alamat, email: parsed.email, noHp: parsed.noHp,
        sekolah: parsed.sekolah, ayah: parsed.ayah, ibu: parsed.ibu, emailOrtu: parsed.emailOrtu,
        kontakDaruratNama: parsed.kontakDaruratNama, kontakDaruratHubungan: parsed.kontakDaruratHubungan,
        kontakDaruratHp: parsed.kontakDaruratHp, alergi: parsed.alergi, riwayatCedera: parsed.riwayatCedera,
      );
    } catch (_) {
      return AthleteProfileDetail(
        tempatTanggalLahir: defaultBirthDate ?? '-', jenisKelamin: defaultGender ?? '-', golonganDarah: '-',
        alamat: '-', email: '-', noHp: '-', sekolah: '-', ayah: '-', ibu: '-', emailOrtu: '-',
        kontakDaruratNama: '-', kontakDaruratHubungan: '-', kontakDaruratHp: '-', alergi: '-', riwayatCedera: '-',
      );
    }
  }

  @override
  Future<List<AthleteModel>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final response = await http.get(Uri.parse(ApiConfig.athletes)).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          // Simpan raw data JSON ke SharedPreferences untuk Offline
          await prefs.setString('cached_athletes_json', response.body);

          final List results = data['data'] ?? [];
          _items.clear();
          for (var e in results) {
            _items.add(AthleteModel(
              id: e['id'].toString(),
              name: e['name'].toString(),
              dojo: e['dojo_id']?.toString() ?? 'Pusat',
              sabuk: e['sabuk']?.toString() ?? 'putih',
              sabukLabel: e['sabuk_label']?.toString() ?? 'Putih',
              sabukColor: e['sabuk_color'] != null ? Color(e['sabuk_color'] as int) : Colors.white,
              pelatih: e['pelatih']?.toString() ?? 'Belum ada',
              tglMasuk: e['created_at']?.toString().split(' ')[0] ?? '2024-01-01',
              status: e['status']?.toString() ?? 'Aktif',
              avatarUrl: e['avatar_url']?.toString() ?? 'https://api.dicebear.com/7.x/avataaars/png?seed=${e['name']}',
              profile: _profileFromJson(e['profile_json']?.toString(), e['birth_date']?.toString(), e['gender']?.toString()),
            ));
          }
          return List.unmodifiable(_items);
        }
      }
    } catch (e) {
      debugPrint('Error fetching athletes: $e. Loading offline cache...');
    }

    // Fallback Offline: Muat dari cache lokal
    final cachedStr = prefs.getString('cached_athletes_json');
    if (cachedStr != null) {
      try {
        final data = json.decode(cachedStr);
        final List results = data['data'] ?? [];
        _items.clear();
        for (var e in results) {
          _items.add(AthleteModel(
            id: e['id'].toString(),
            name: e['name'].toString(),
            dojo: e['dojo_id']?.toString() ?? 'Pusat',
            sabuk: e['sabuk']?.toString() ?? 'putih',
            sabukLabel: e['sabuk_label']?.toString() ?? 'Putih',
            sabukColor: e['sabuk_color'] != null ? Color(e['sabuk_color'] as int) : Colors.white,
            pelatih: e['pelatih']?.toString() ?? 'Belum ada',
            tglMasuk: e['created_at']?.toString().split(' ')[0] ?? '2024-01-01',
            status: e['status']?.toString() ?? 'Aktif',
            avatarUrl: e['avatar_url']?.toString() ?? 'https://api.dicebear.com/7.x/avataaars/png?seed=${e['name']}',
            profile: _profileFromJson(e['profile_json']?.toString(), e['birth_date']?.toString(), e['gender']?.toString()),
          ));
        }
      } catch (_) {}
    }

    return List.unmodifiable(_items);
  }

  @override
  Future<AthleteModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> create(AthleteModel item) async {
    try {
      // Ambil daftar dojo dari API untuk mendapatkan ID asli
      final dojos = await ApiClient.getList(ApiConfig.dojos);
      String realDojoId = '';
      if (dojos.isNotEmpty) {
        // Cari dojo yang namanya mirip
        final match = dojos.firstWhere(
          (d) => d['name'].toString().toLowerCase() == item.dojo.toLowerCase(),
          orElse: () => dojos.first,
        );
        realDojoId = match['id'].toString();
      } else {
        // Jika belum ada dojo sama sekali, buat dojo darurat
        realDojoId = 'dojo-${DateTime.now().millisecondsSinceEpoch}';
        await ApiClient.post(ApiConfig.dojos, {
          'id': realDojoId,
          'name': item.dojo.isNotEmpty ? item.dojo : 'Dojo Utama',
          'branch': 'Pengcab Kabupaten',
          'address': '-',
        });
      }

      final response = await http.post(
        Uri.parse(ApiConfig.athletes),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id': item.id, // <-- Ini yang kurang! Mengirim NIA buatan pengguna
          'name': item.name,
          'gender': item.profile.jenisKelamin,
          'birth_date': item.profile.tempatTanggalLahir,
          'dojo_id': realDojoId,
          'branch': 'Pengcab Kabupaten',
          'sabuk': item.sabuk,
          'sabuk_label': item.sabukLabel,
          'sabuk_color': item.sabukColor.toARGB32(), // or just item.sabukColor.value
          'pelatih': item.pelatih,
          'status': item.status,
          'avatar_url': item.avatarUrl,
          'profile_json': json.encode(item.profile.toJson()),
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        final newId = data['id'];
        _items.add(AthleteModel(
          id: newId,
          name: item.name,
          dojo: item.dojo,
          sabuk: item.sabuk,
          sabukLabel: item.sabukLabel,
          sabukColor: item.sabukColor,
          pelatih: item.pelatih,
          tglMasuk: item.tglMasuk,
          status: item.status,
          avatarUrl: item.avatarUrl,
          profile: item.profile,
        ));
      } else {
        debugPrint('Failed to create athlete: ${response.body}');
        _items.add(item); // Fallback to local if API fails
      }
    } catch (e) {
      debugPrint('Error creating athlete: $e');
      _items.add(item); // Fallback to local
    }
  }

  @override
  Future<void> update(AthleteModel item) async {
    try {
      // Ambil daftar dojo dari API untuk mendapatkan ID asli
      final dojos = await ApiClient.getList(ApiConfig.dojos);
      String realDojoId = '';
      if (dojos.isNotEmpty) {
        // Cari dojo yang namanya mirip
        final match = dojos.firstWhere(
          (d) => d['name'].toString().toLowerCase() == item.dojo.toLowerCase(),
          orElse: () => dojos.first,
        );
        realDojoId = match['id'].toString();
      } else {
        // Jika belum ada dojo sama sekali, buat dojo darurat
        realDojoId = 'dojo-${DateTime.now().millisecondsSinceEpoch}';
        await ApiClient.post(ApiConfig.dojos, {
          'id': realDojoId,
          'name': item.dojo.isNotEmpty ? item.dojo : 'Dojo Utama',
          'branch': 'Pengcab Kabupaten',
          'address': '-',
        });
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.athletes}/${item.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id': item.id,
          'name': item.name,
          'gender': item.profile.jenisKelamin,
          'birth_date': item.profile.tempatTanggalLahir,
          'dojo_id': realDojoId,
          'branch': 'Pengcab Kabupaten',
          'sabuk': item.sabuk,
          'sabuk_label': item.sabukLabel,
          'sabuk_color': item.sabukColor.toARGB32(),
          'pelatih': item.pelatih,
          'status': item.status,
          'avatar_url': item.avatarUrl,
          'profile_json': json.encode(item.profile.toJson()),
        }),
      );

      if (response.statusCode == 200) {
        final index = _items.indexWhere((existing) => existing.id == item.id);
        if (index >= 0) {
          _items[index] = item;
        }
      } else {
        debugPrint('Failed to update athlete: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error updating athlete: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.athletes}/$id'),
      );

      if (response.statusCode == 200) {
        _items.removeWhere((item) => item.id == id);
      } else {
        debugPrint('Failed to delete athlete: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error deleting athlete: $e');
    }
  }
}


