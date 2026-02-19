class ServerListResponse {
  const ServerListResponse({required this.items, required this.total});

  final List<String> items;
  final int total;

  factory ServerListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems.map((e) => e.toString()).toList(growable: false)
        : const <String>[];
    final total = json['total'] is int ? json['total'] as int : items.length;

    return ServerListResponse(items: items, total: total);
  }
}
