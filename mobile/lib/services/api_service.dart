import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/contact.dart';

const String baseUrl = 'http://192.168.1.5:3000';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  static const _timeout = Duration(seconds: 10);

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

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
          'Tidak bisa terhubung ke server. Pastikan server jalan dan satu Wi-Fi.');
    } on http.ClientException {
      throw ApiException('Koneksi ke server gagal.');
    }
  }

  Future<List<Contact>> getContacts({String search = ''}) async {
    final res = await _send(() => http
        .get(_uri('/api/contacts', {'search': search, 'limit': '100'})));
    final data = jsonDecode(res.body)['data'] as List;
    return data.map((e) => Contact.fromJson(e)).toList();
  }

  Future<Contact> createContact(Contact c) async {
    final res = await _send(() => http.post(_uri('/api/contacts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(c.toJson())));
    return Contact.fromJson(jsonDecode(res.body));
  }

  Future<Contact> updateContact(Contact c) async {
    final res = await _send(() => http.put(_uri('/api/contacts/${c.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(c.toJson())));
    return Contact.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteContact(int id) async {
    await _send(() => http.delete(_uri('/api/contacts/$id')));
  }

  /// Dipakai nanti di Tahap 7 (cek duplikat setelah scan)
  Future<List<Contact>> checkDuplicate(
      {String phone = '', String email = ''}) async {
    final res = await _send(() => http.get(
        _uri('/api/contacts/check', {'phone': phone, 'email': email})));
    final body = jsonDecode(res.body);
    return (body['matches'] as List).map((e) => Contact.fromJson(e)).toList();
  }
}