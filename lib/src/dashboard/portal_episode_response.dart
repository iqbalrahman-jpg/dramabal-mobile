class PortalEpisodeResponse {
  const PortalEpisodeResponse({
    required this.app,
    required this.id,
    required this.title,
    required this.url,
    required this.subtitle,
  });

  final String app;
  final String id;
  final String title;
  final String url;
  final String subtitle;

  factory PortalEpisodeResponse.fromJson(Map<String, dynamic> json) {
    return PortalEpisodeResponse(
      app: json['app']?.toString() ?? '',
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
    );
  }
}
