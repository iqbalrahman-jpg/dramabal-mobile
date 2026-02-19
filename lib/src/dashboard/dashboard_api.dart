import 'dart:convert';

import 'package:http/http.dart' as http;

import 'server_list_response.dart';

class DashboardApi {
  const DashboardApi(this.baseUrl, {http.Client? client}) : _client = client;

  final String baseUrl;
  final http.Client? _client;

  Future<ServerListResponse> fetchServerList() async {
    final uri = Uri.parse('$baseUrl/v1/server/list');
    final client = _client ?? http.Client();
    final shouldCloseClient = _client == null;

    try {
      final response = await client.get(uri);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Request failed (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response format');
      }
      return ServerListResponse.fromJson(decoded);
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }
}
