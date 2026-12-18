import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact.dart';
import '../models/item.dart';

const String defaultBaseUrl = 'http://192.168.1.8:3000';
const String _serverUrlPrefKey = 'server_base_url';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  static const _timeout = Duration(seconds: 10);

  static String normalizeBaseUrl(String rawUrl) {
    var cleaned = rawUrl.trim();
    if (cleaned.isEmpty) {
      return defaultBaseUrl;
    }

    if (!cleaned.startsWith('http://') && !cleaned.startsWith('https://')) {
      cleaned = 'http://$cleaned';
    }

    while (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }

    if (cleaned.toLowerCase().endsWith('/api')) {
      cleaned = cleaned.substring(0, cleaned.length - 4);
    }

    return cleaned.isEmpty ? defaultBaseUrl : cleaned;
  }

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_serverUrlPrefKey);
    return normalizeBaseUrl(saved ?? defaultBaseUrl);
  }

  static Future<String> setBaseUrl(String newUrl) async {
    final normalized = normalizeBaseUrl(newUrl);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverUrlPrefKey, normalized);
    return normalized;
  }

  static Future<void> resetBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_serverUrlPrefKey);
  }

  Future<Uri> _uri(String path, [Map<String, String>? query]) async {
    final baseUrl = await getBaseUrl();
    return Uri.parse('$baseUrl$path').replace(queryParameters: query);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(_timeout);
      if (res.statusCode >= 400) {
        String msg = 'Terjadi kesalahan (${res.statusCode})';
        try {
          final body = jsonDecode(res.body);
          msg = body['message'] ?? msg;
          if (body['errors'] is List) {
            msg = (body['errors'] as List).join('\n');
          }
        } catch (_) {}
        throw ApiException(msg);
      }
      return res;
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Cek koneksi dan server.');
    } on SocketException {
      throw ApiException(
        'Tidak bisa terhubung ke server. Pastikan server jalan dan satu jaringan.',
      );
    } on http.ClientException {
      throw ApiException('Koneksi ke server gagal.');
    }
  }

  Future<List<Contact>> getContacts({String search = ''}) async {
    final uri = await _uri('/api/contacts', {'search': search, 'limit': '100'});
    final res = await _send(() => http.get(uri));
    final data = jsonDecode(res.body)['data'] as List;
    return data.map((e) => Contact.fromJson(e)).toList();
  }

  Future<Contact> createContact(Contact c) async {
    final uri = await _uri('/api/contacts');
    final res = await _send(
      () => http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(c.toJson()),
      ),
    );
    return Contact.fromJson(jsonDecode(res.body));
  }

  Future<Contact> updateContact(Contact c) async {
    final uri = await _uri('/api/contacts/${c.id}');
    final res = await _send(
      () => http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(c.toJson()),
      ),
    );
    return Contact.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteContact(int id) async {
    final uri = await _uri('/api/contacts/$id');
    await _send(() => http.delete(uri));
  }

  Future<List<Contact>> checkDuplicate({
    String phone = '',
    String email = '',
  }) async {
    final uri = await _uri('/api/contacts/check', {
      'phone': phone,
      'email': email,
    });
    final res = await _send(() => http.get(uri));
    final body = jsonDecode(res.body);
    return (body['matches'] as List).map((e) => Contact.fromJson(e)).toList();
  }

  // ---------- Inventaris (barang) ----------

  Future<List<Item>> getItems({
    String search = '',
    String? condition,
    int? supplierId,
  }) async {
    final query = <String, String>{'search': search, 'limit': '100'};
    if (condition != null) query['condition'] = condition;
    if (supplierId != null) query['supplier_id'] = '$supplierId';

    final uri = await _uri('/api/items', query);
    final res = await _send(() => http.get(uri));
    final data = jsonDecode(res.body)['data'] as List;
    return data.map((e) => Item.fromJson(e)).toList();
  }

  Future<Item> createItem(Item item) async {
    final uri = await _uri('/api/items');
    final res = await _send(
      () => http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(item.toJson()),
      ),
    );
    return Item.fromJson(jsonDecode(res.body));
  }

  Future<Item> updateItem(Item item) async {
    final uri = await _uri('/api/items/${item.id}');
    final res = await _send(
      () => http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(item.toJson()),
      ),
    );
    return Item.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteItem(int id) async {
    final uri = await _uri('/api/items/$id');
    await _send(() => http.delete(uri));
  }
}
