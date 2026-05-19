import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../config/api_config.dart';
import '../theme/app_colors.dart';

class UpdateCheckerService {
  // ValueNotifier yang menyimpan data update jika tersedia (untuk banner dashboard yang soft)
  static final ValueNotifier<Map<String, dynamic>?> updateNotifier = ValueNotifier<Map<String, dynamic>?>(null);

  // Cegah dialog muncul berkali-kali selama aplikasi belum ditutup (khusus force update)
  static bool _hasShownUpdateDialog = false;

  static Future<void> checkUpdate(BuildContext context) async {
    // Jalankan pengecekan update untuk semua platform
    try {
      final response = await http.get(Uri.parse(ApiConfig.appVersionInfo)).timeout(const Duration(seconds: 4));
      if (response.statusCode != 200) return;

      final resData = json.decode(response.body);
      if (resData['success'] != true) return;

      final data = resData['data'];
      final String latestVersion = data['latest_version'];
      final String apkUrl = data['apk_url'];
      final bool forceUpdate = data['force_update'] ?? false;
      final List<dynamic> changelog = data['changelog'] ?? [];

      // Bandingkan versi lokal dengan versi server
      if (_isNewerVersion(ApiConfig.currentAppVersion, latestVersion)) {
        if (forceUpdate) {
          if (_hasShownUpdateDialog) return;
          if (!context.mounted) return;
          _showUpdateDialog(context, latestVersion, apkUrl, forceUpdate, changelog);
        } else {
          // Jika update biasa/opsional, simpan di notifier agar dashboard memunculkan banner kecil!
          updateNotifier.value = {
            'latest_version': latestVersion,
            'apk_url': apkUrl,
            'changelog': changelog,
          };
        }
      } else {
        updateNotifier.value = null;
      }
    } catch (e) {
      debugPrint('Gagal mengecek update: $e');
    }
  }

  // Fungsi pembanding versi sederhana (misal: "1.0.0" vs "1.0.1")
  static bool _isNewerVersion(String current, String latest) {
    try {
      final currentParts = current.split('.').map(int.parse).toList();
      final latestParts = latest.split('.').map(int.parse).toList();
      
      for (var i = 0; i < latestParts.length; i++) {
        if (i >= currentParts.length) return true;
        if (latestParts[i] > currentParts[i]) return true;
        if (latestParts[i] < currentParts[i]) return false;
      }
    } catch (_) {}
    return false;
  }

  static void _showUpdateDialog(
    BuildContext context,
    String latestVersion,
    String apkUrl,
    bool forceUpdate,
    List<dynamic> changelog,
  ) {
    _hasShownUpdateDialog = true; // Tandai bahwa dialog sudah dimunculkan
    
    showDialog(
      context: context,
      barrierDismissible: !forceUpdate, // Jika force update, tidak bisa klik luar dialog untuk menutup
      builder: (BuildContext context) {
        return PopScope(
          canPop: !forceUpdate, // Mencegah tombol back di Android jika wajib update
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                const Icon(Icons.system_update, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pembaruan Tersedia v$latestVersion',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Versi terbaru aplikasi INKAI telah dirilis. Silakan lakukan pembaruan untuk menikmati fitur terbaru:',
                  style: TextStyle(fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 12),
                if (changelog.isNotEmpty) ...[
                  const Text('Yang Baru:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  ...changelog.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Expanded(
                          child: Text(
                            item.toString(),
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ],
            ),
            actions: [
              if (!forceUpdate)
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Nanti Saja', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
              ElevatedButton(
                onPressed: () async {
                  final uri = Uri.parse(apkUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Update Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }
}
