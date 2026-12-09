import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  /// Code applicatif renvoyé par l'API (par ex. « email_non_verifie »).
  final String? code;
  const ApiException(this.statusCode, this.message, {this.code});
  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  final StorageService _storage;
  ApiService(this._storage);

  Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<http.Response> _request(String method, String path,
      {Map<String, dynamic>? body, bool retry = true}) async {
    final token = await _storage.getAccessToken();
    final uri = Uri.parse('${AppStrings.baseUrl}$path');
    http.Response response = await _send(method, uri, _headers(token), body);
    if (response.statusCode == 401 && retry) {
      final refreshed = await _refreshToken();
      if (refreshed) {
        final newToken = await _storage.getAccessToken();
        response = await _send(method, uri, _headers(newToken), body);
      }
    }
    return response;
  }

  Future<http.Response> _send(String method, Uri uri,
      Map<String, String> headers, Map<String, dynamic>? body) async {
    final encoded = body != null ? jsonEncode(body) : null;
    switch (method) {
      case 'GET': return http.get(uri, headers: headers);
      case 'POST': return http.post(uri, headers: headers, body: encoded);
      case 'DELETE': return http.delete(uri, headers: headers);
      default: throw ApiException(0, 'Méthode inconnue');
    }
  }

  Future<bool> _refreshToken() async {
    final refresh = await _storage.getRefreshToken();
    if (refresh == null) { await _storage.clearTokens(); return false; }
    try {
      final uri = Uri.parse('${AppStrings.baseUrl}/auth/refresh/');
      final response = await http.post(uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'refresh': refresh}));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        await _storage.saveAccessToken(data['access'] as String);
        return true;
      }
    } catch (_) {}
    await _storage.clearTokens();
    return false;
  }

  Future<Map<String, dynamic>> get(String path) async {
    final r = await _request('GET', path);
    _checkStatus(r);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getList(String path) async {
    final r = await _request('GET', path);
    _checkStatus(r);
    return jsonDecode(r.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body,
      {bool auth = true}) async {
    final r = auth
        ? await _request('POST', path, body: body)
        : await _sendNoAuth('POST', path, body);
    _checkStatus(r);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<void> delete(String path) async {
    final r = await _request('DELETE', path);
    if (r.statusCode != 204 && r.statusCode != 200) {
      throw ApiException(r.statusCode, r.body);
    }
  }

  Future<void> sendFeedback({required int messageId, required int vote}) async {
    await post(
      '/feedback/$messageId/',
      {'vote': vote == 1 ? 'positif' : 'negatif'},
    );
  }

  Stream<Map<String, dynamic>> postStream(
      String path, Map<String, dynamic> body) async* {
    final token = await _storage.getAccessToken();
    final uri = Uri.parse('${AppStrings.baseUrl}$path');
    final client = http.Client();
    try {
      final request = http.Request('POST', uri)
        ..headers['Content-Type'] = 'application/json'
        ..headers['Authorization'] = 'Bearer $token'
        ..headers['Accept'] = 'text/event-stream'
        ..headers['Cache-Control'] = 'no-cache'
        ..body = jsonEncode(body);
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw ApiException(response.statusCode, 'Erreur streaming');
      }
      String buffer = '';
      await for (final bytes in response.stream) {
        buffer += utf8.decode(bytes);
        while (buffer.contains('\n')) {
          final idx = buffer.indexOf('\n');
          final line = buffer.substring(0, idx).trim();
          buffer = buffer.substring(idx + 1);
          if (line.startsWith('data: ')) {
            final jsonStr = line.substring(6).trim();
            if (jsonStr.isEmpty) continue;
            try {
              final data = jsonDecode(jsonStr) as Map<String, dynamic>;
              if (data.containsKey('ping')) continue;
              yield data;
            } catch (_) {}
          }
        }
      }
    } finally {
      client.close();
    }
  }

  Future<http.Response> _sendNoAuth(
      String method, String path, Map<String, dynamic> body) {
    final uri = Uri.parse('${AppStrings.baseUrl}$path');
    return http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body));
  }

  void _checkStatus(http.Response r) {
    if (r.statusCode >= 400) {
      String msg = r.body;
      String? code;
      try {
        final d = jsonDecode(r.body);
        // detail peut être une chaîne, ou un objet {code, detail} (email non vérifié).
        final detail = d['detail'];
        if (detail is Map) {
          code = detail['code']?.toString();
          msg = (detail['detail'] ?? detail['message'] ?? r.body).toString();
        } else {
          msg = (detail ?? d['error'] ?? d['erreur'] ?? r.body).toString();
        }
        code ??= d['code']?.toString();
      } catch (_) {}
      throw ApiException(r.statusCode, msg, code: code);
    }
  }

  Future<Map<String, dynamic>> postMultipart(
      String path, String filePath, String fieldName) async {
    final token = await _storage.getAccessToken();
    final uri = Uri.parse('${AppStrings.baseUrl}$path');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(await http.MultipartFile.fromPath(fieldName, filePath));
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    _checkStatus(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}