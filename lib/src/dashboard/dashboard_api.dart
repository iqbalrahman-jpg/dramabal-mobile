import 'dart:convert';

import 'package:http/http.dart' as http;

import 'portal_detail_response.dart';
import 'portal_dashboard_response.dart';
import 'portal_episode_response.dart';
import 'portal_search_response.dart';
import 'server_list_response.dart';

class DashboardApi {
  const DashboardApi(this.baseUrl, {http.Client? client}) : _client = client;

  final String baseUrl;
  final http.Client? _client;

  Future<ServerListResponse> fetchServerList() async {
    final uri = Uri.parse('$baseUrl/v1/server/list');
    return _get(uri, ServerListResponse.fromJson);
  }

  Future<PortalDashboardResponse> fetchPortalDashboard(String appName) async {
    final encodedName = Uri.encodeComponent(appName);
    final uri = Uri.parse('$baseUrl/v1/$encodedName/dashboard');
    return _get(uri, PortalDashboardResponse.fromJson);
  }

  Future<PortalSearchResponse> fetchPortalSearch(
    String appName,
    String keyword,
  ) async {
    final encodedName = Uri.encodeComponent(appName);
    final uri = Uri.parse(
      '$baseUrl/v1/$encodedName/search?name=${Uri.encodeQueryComponent(keyword)}',
    );
    return _get(uri, PortalSearchResponse.fromJson);
  }

  Future<PortalDetailResponse> fetchPortalDetail(
    String appName,
    String itemId,
  ) async {
    final encodedName = Uri.encodeComponent(appName);
    final encodedId = Uri.encodeComponent(itemId);
    final uri = Uri.parse('$baseUrl/v1/$encodedName/detail/$encodedId');
    return _get(uri, PortalDetailResponse.fromJson);
  }

  Future<PortalEpisodeResponse> fetchEpisodeUrl(
    String appName,
    String episodeId,
  ) async {
    final encodedName = Uri.encodeComponent(appName);
    final encodedEpisodeId = Uri.encodeComponent(episodeId);
    final uri = Uri.parse('$baseUrl/v1/$encodedName/episode/$encodedEpisodeId');
    return _get(uri, PortalEpisodeResponse.fromJson);
  }

  Future<T> _get<T>(Uri uri, T Function(Map<String, dynamic>) parser) async {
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
      return parser(decoded);
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }
}
