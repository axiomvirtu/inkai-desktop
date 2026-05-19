import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../auth/app_session.dart';
import '../config/role_features.dart';

class OneSignalService {
  // Cache in-memory untuk membatasi API hit agar 100% bebas dari rate limit (429 Too Many Requests)
  static List<Map<String, String>>? _cachedNotifications;
  static DateTime? _lastFetchTime;
  static const String _offlineKey = 'cached_notifications_history';

  /// Mengambil riwayat notifikasi secara aman dari backend Cloudflare Worker,
  /// dengan tambahan logika cache 1 menit dan fallback offline (SharedPreferences).
  static Future<List<Map<String, String>>> fetchNotifications() async {
    final prefs = await SharedPreferences.getInstance();

    // Jika ada cache in-memory yang valid (< 60 detik), langsung kembalikan cache
    if (_cachedNotifications != null && _lastFetchTime != null) {
      final diff = DateTime.now().difference(_lastFetchTime!);
      if (diff.inSeconds < 60) {
        return _cachedNotifications!;
      }
    }

    try {
      final dojoId = AppSession.dojoId ?? '';
      final roleStr = AppSession.role.apiRole;
      final url = Uri.parse('${ApiConfig.baseUrl}/api/notifications?dojo_id=$dojoId&role=$roleStr');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
        },
      ).timeout(const Duration(seconds: 4)); // Cepat berpindah ke offline jika jaringan macet

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] != true) {
          return _getOfflineFallback(prefs, data['message']?.toString() ?? 'Gagal mengambil notifikasi.');
        }

        final List<dynamic> notifications = data['data'] ?? [];

        if (notifications.isEmpty) {
          final List<Map<String, String>> emptyResult = [
            {
              'title': 'Belum Ada Notifikasi',
              'body': 'Belum ada pengumuman terbaru saat ini.',
              'time': 'Sekarang',
            }
          ];
          await prefs.setString(_offlineKey, json.encode(emptyResult));
          _cachedNotifications = emptyResult;
          _lastFetchTime = DateTime.now();
          return emptyResult;
        }

        final List<Map<String, String>> result = [];
        for (var notif in notifications) {
          final Map<String, dynamic> headings = notif['headings'] ?? {};
          final Map<String, dynamic> contents = notif['contents'] ?? {};

          final String title = headings['id'] ?? headings['ms'] ?? headings['en'] ?? (headings.isNotEmpty ? headings.values.first.toString() : 'Info INKAI');
          final String body = contents['id'] ?? contents['ms'] ?? contents['en'] ?? (contents.isNotEmpty ? contents.values.first.toString() : 'Ada informasi terbaru untuk Anda.');

          String timeStr = 'Baru saja';
          final int? completedAtSec = notif['completed_at'];
          if (completedAtSec != null) {
            final DateTime completedAt = DateTime.fromMillisecondsSinceEpoch(completedAtSec * 1000);
            final Duration diff = DateTime.now().difference(completedAt);
            
            if (diff.inMinutes < 1) {
              timeStr = 'Baru saja';
            } else if (diff.inMinutes < 60) {
              timeStr = '${diff.inMinutes} menit yang lalu';
            } else if (diff.inHours < 24) {
              timeStr = '${diff.inHours} jam yang lalu';
            } else {
              timeStr = '${diff.inDays} hari yang lalu';
            }
          }

          result.add({
            'title': title,
            'body': body,
            'time': timeStr,
          });
        }

        // Simpan hasil ke cache persistent lokal (SharedPreferences) untuk offline
        await prefs.setString(_offlineKey, json.encode(result));

        // Simpan ke in-memory cache
        _cachedNotifications = result;
        _lastFetchTime = DateTime.now();
        return result;
      } else {
        String errMsg = 'Server Error (${response.statusCode})';
        try {
          final err = json.decode(response.body);
          if (err['message'] != null) {
            errMsg = err['message'].toString();
          }
        } catch (_) {}
        return _getOfflineFallback(prefs, errMsg);
      }
    } catch (e) {
      // Jika terjadi kesalahan jaringan atau offline, langsung gunakan data lokal offline!
      return _getOfflineFallback(prefs, 'Offline ($e)');
    }
  }

  /// Membaca data notifikasi offline dari SharedPreferences
  static List<Map<String, String>> _getOfflineFallback(SharedPreferences prefs, String reason) {
    final cachedStr = prefs.getString(_offlineKey);
    if (cachedStr != null) {
      try {
        final List<dynamic> decoded = json.decode(cachedStr);
        return decoded.map((e) => Map<String, String>.from(e)).toList();
      } catch (_) {}
    }
    return [
      {
        'title': 'Belum Ada Notifikasi',
        'body': 'Belum ada pengumuman terbaru saat ini. Hubungkan internet untuk memperbarui.',
        'time': 'Sekarang',
      }
    ];
  }

  /// Mengirim push notification ke semua anggota secara aman via backend Cloudflare Worker
  static Future<bool> sendNotification(String title, String body, {String? targetDojoId, List<String>? targetRoles}) async {
    try {
      final finalDojoId = targetDojoId ?? (AppSession.role == AppRole.pengurusDojo ? AppSession.dojoId : null);
      final url = Uri.parse('${ApiConfig.baseUrl}/api/notifications');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: json.encode({
          'title': title,
          'body': body,
          'dojo_id': finalDojoId ?? '',
          'target_roles': targetRoles ?? ['Semua'],
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final success = data['success'] == true;
        if (success) {
          // Reset cache jika pengiriman sukses agar user langsung melihat pengumuman baru yang baru saja dikirim
          _cachedNotifications = null;
          _lastFetchTime = null;
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove(_offlineKey);
        }
        return success;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
