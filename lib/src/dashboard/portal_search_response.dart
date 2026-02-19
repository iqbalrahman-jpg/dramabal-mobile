import 'portal_dashboard_response.dart';

class PortalSearchResponse {
  const PortalSearchResponse({
    required this.app,
    required this.keyword,
    required this.items,
    required this.total,
  });

  final String app;
  final String keyword;
  final List<PortalDashboardItem> items;
  final int total;

  factory PortalSearchResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(PortalDashboardItem.fromJson)
              .toList(growable: false)
        : const <PortalDashboardItem>[];

    return PortalSearchResponse(
      app: json['app']?.toString() ?? '',
      keyword: json['keyword']?.toString() ?? '',
      items: items,
      total: json['total'] is int ? json['total'] as int : items.length,
    );
  }
}
