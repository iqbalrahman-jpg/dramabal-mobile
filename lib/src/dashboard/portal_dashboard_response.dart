class PortalDashboardResponse {
  const PortalDashboardResponse({
    required this.app,
    required this.items,
    required this.total,
  });

  final String app;
  final List<PortalDashboardItem> items;
  final int total;

  factory PortalDashboardResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(PortalDashboardItem.fromJson)
              .toList(growable: false)
        : const <PortalDashboardItem>[];

    return PortalDashboardResponse(
      app: json['app']?.toString() ?? '',
      items: items,
      total: json['total'] is int ? json['total'] as int : items.length,
    );
  }
}

class PortalDashboardItem {
  const PortalDashboardItem({
    required this.id,
    required this.title,
    required this.thumbnail,
  });

  final String id;
  final String title;
  final String thumbnail;

  factory PortalDashboardItem.fromJson(Map<String, dynamic> json) {
    return PortalDashboardItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
    );
  }
}
