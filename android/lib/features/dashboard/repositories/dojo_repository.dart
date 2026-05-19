import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/api_config.dart';
import '../models/dojo_model.dart';
import '../../../core/repositories/base_repository.dart';

class DojoRepository implements BaseRepository<DojoModel> {
  final List<DojoModel> _items = [];

  @override
  Future<List<DojoModel>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final response = await http.get(Uri.parse(ApiConfig.dojos)).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          // Simpan raw data JSON ke SharedPreferences untuk Offline
          await prefs.setString('cached_dojos_json', response.body);

          final List results = data['data'] ?? [];
          _items.clear();
          for (var e in results) {
            _items.add(DojoModel(
              id: e['id'].toString(),
              name: e['name'].toString(),
              kota: e['branch']?.toString() ?? 'Pasuruan',
              provinsi: e['provinsi']?.toString() ?? 'Jawa Timur',
              pengurus: e['pengurus']?.toString() ?? 'Admin Dojo',
              jumlahPelatih: e['jumlah_pelatih'] ?? 2,
              jumlahAtlet: e['jumlah_atlet'] ?? 15,
              status: e['status']?.toString() ?? 'Aktif',
              imageUrl: e['image_url']?.toString() ?? '',
              lokasiLabel: e['address']?.toString() ?? '-',
              summary: const DojoSummaryDetail(
                namaSingkat: 'DJ',
                alamat: '',
                telepon: '-',
                email: '-',
                tahunBerdiri: '2020',
                ketua: '-',
                sekretaris: '-',
                bendahara: '-',
                totalAtlet: 15,
                totalPelatih: 2,
                totalPengurus: 1,
                jadwalAktif: 2,
              ),
            ));
          }
          return List.unmodifiable(_items);
        }
      }
    } catch (e) {
      debugPrint('Error fetching dojos: $e. Loading offline cache...');
    }

    // Fallback Offline: Muat dari cache lokal
    final cachedStr = prefs.getString('cached_dojos_json');
    if (cachedStr != null) {
      try {
        final data = json.decode(cachedStr);
        final List results = data['data'] ?? [];
        _items.clear();
        for (var e in results) {
          _items.add(DojoModel(
            id: e['id'].toString(),
            name: e['name'].toString(),
            kota: e['branch']?.toString() ?? 'Pasuruan',
            provinsi: e['provinsi']?.toString() ?? 'Jawa Timur',
            pengurus: e['pengurus']?.toString() ?? 'Admin Dojo',
            jumlahPelatih: e['jumlah_pelatih'] ?? 2,
            jumlahAtlet: e['jumlah_atlet'] ?? 15,
            status: e['status']?.toString() ?? 'Aktif',
            imageUrl: e['image_url']?.toString() ?? '',
            lokasiLabel: e['address']?.toString() ?? '-',
            summary: const DojoSummaryDetail(
              namaSingkat: 'DJ',
              alamat: '',
              telepon: '-',
              email: '-',
              tahunBerdiri: '2020',
              ketua: '-',
              sekretaris: '-',
              bendahara: '-',
              totalAtlet: 15,
              totalPelatih: 2,
              totalPengurus: 1,
              jadwalAktif: 2,
            ),
          ));
        }
      } catch (_) {}
    }

    return List.unmodifiable(_items);
  }

  @override
  Future<DojoModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> create(DojoModel item) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.dojos),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id': item.id,
          'name': item.name,
          'branch': item.kota,
          'address': item.lokasiLabel,
          'provinsi': item.provinsi,
          'pengurus': item.pengurus,
          'status': item.status,
          'image_url': item.imageUrl,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        final newId = data['id'];
        _items.add(DojoModel(
          id: newId,
          name: item.name,
          kota: item.kota,
          provinsi: item.provinsi,
          pengurus: item.pengurus,
          jumlahPelatih: item.jumlahPelatih,
          jumlahAtlet: item.jumlahAtlet,
          status: item.status,
          imageUrl: item.imageUrl,
          lokasiLabel: item.lokasiLabel,
          summary: item.summary,
        ));
      } else {
        debugPrint('Failed to create dojo: ${response.body}');
        _items.add(item); // Fallback to local if API fails
      }
    } catch (e) {
      debugPrint('Error creating dojo: $e');
      _items.add(item); // Fallback to local
    }
  }

  @override
  Future<void> update(DojoModel item) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.dojos}/${item.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': item.name,
          'branch': item.kota,
          'address': item.lokasiLabel,
          'provinsi': item.provinsi,
          'pengurus': item.pengurus,
          'status': item.status,
          'image_url': item.imageUrl,
        }),
      );

      if (response.statusCode == 200) {
        final index = _items.indexWhere((existing) => existing.id == item.id);
        if (index >= 0) {
          _items[index] = item;
        }
      } else {
        debugPrint('Failed to update dojo: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error updating dojo: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.dojos}/$id'),
      );

      if (response.statusCode == 200) {
        _items.removeWhere((item) => item.id == id);
      } else {
        debugPrint('Failed to delete dojo: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error deleting dojo: $e');
    }
  }
}


