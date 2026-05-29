import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/reimburse_request.dart';

class ApiBackend {
  ApiBackend({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = Uri.parse(baseUrl ?? _defaultBaseUrl);

  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _defaultBaseUrl = _configuredBaseUrl == ''
      ? 'http://10.0.2.2:3000'
      : _configuredBaseUrl;

  final http.Client _client;
  final Uri _baseUrl;

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      _uri('/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    return response.statusCode == 200;
  }

  Future<void> submitReimburse(ReimburseRequest request) async {
    final response = await _client.post(
      _uri('/api/reimbursements'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiBackendException(
        'Backend rejected reimbursement request with status ${response.statusCode}.',
      );
    }
  }

  Uri _uri(String path) {
    return _baseUrl.replace(path: path);
  }
}

class ApiBackendException implements Exception {
  const ApiBackendException(this.message);

  final String message;

  @override
  String toString() => message;
}
