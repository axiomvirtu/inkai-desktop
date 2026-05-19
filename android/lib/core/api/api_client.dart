import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/app_session.dart';
import '../auth/token_storage.dart';

class ApiClient {
  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      var token = AppSession.authToken;
      token ??= await TokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Future<List<Map<String, dynamic>>> getList(
    String url, {
    bool auth = false,
  }) async {
    try {
      final response = await http.get(Uri.parse(url), headers: await _headers(auth: auth)).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (data['success'] == true) {
          final list = data['data'];
          if (list is List) {
            final List<Map<String, dynamic>> parsedList = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
            
            // Simpan cache local JSON untuk offline
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('cached_api_list_$url', response.body);
            
            return parsedList;
          }
        }
      }
    } catch (e) {
      debugPrint('GET $url failed: $e. Checking offline cache...');
    }

    // Fallback offline
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString('cached_api_list_$url');
      if (cachedStr != null) {
        final data = json.decode(cachedStr) as Map<String, dynamic>;
        final list = data['data'];
        if (list is List) {
          debugPrint('SUCCESSFUL OFFLINE FALLBACK FOR: $url');
          return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      }
    } catch (ex) {
      debugPrint('Failed to load offline cache for $url: $ex');
    }

    return [];
  }

  static Future<Map<String, dynamic>?> post(
    String url,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: await _headers(auth: auth),
        body: json.encode(body),
      );
      final data = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }
      debugPrint('POST $url → ${response.statusCode}: ${data['message']}');
      return data;
    } catch (e) {
      debugPrint('POST $url failed: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> put(
    String url,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: await _headers(auth: auth),
        body: json.encode(body),
      );
      final data = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }
      debugPrint('PUT $url → ${response.statusCode}: ${data['message']}');
      return data;
    } catch (e) {
      debugPrint('PUT $url failed: $e');
      return null;
    }
  }

  static Future<bool> delete(String url, {bool auth = false}) async {
    try {
      final response = await http.delete(Uri.parse(url), headers: await _headers(auth: auth));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('DELETE $url failed: $e');
      return false;
    }
  }

  static Future<String?> uploadFile(
    String url,
    List<int> bytes,
    String filename, {
    bool auth = false,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(url));
      
      var token = AppSession.authToken;
      token ??= await TokenStorage.getToken();
      if (auth && token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['url']?.toString();
        }
      }
      debugPrint('UPLOAD failed: ${response.body}');
      return null;
    } catch (e) {
      debugPrint('UPLOAD $url failed: $e');
      return null;
    }
  }
}
