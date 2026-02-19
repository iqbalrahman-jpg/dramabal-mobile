class PortalDetailResponse {
  const PortalDetailResponse({
    required this.app,
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.synopsis,
    required this.totalEpisodes,
    required this.episodes,
  });

  final String app;
  final String id;
  final String title;
  final String thumbnail;
  final String synopsis;
  final int totalEpisodes;
  final List<PortalEpisode> episodes;

  factory PortalDetailResponse.fromJson(Map<String, dynamic> json) {
    final rawEpisodes = json['episodes'];
    final episodes = rawEpisodes is List
        ? rawEpisodes
              .whereType<Map<String, dynamic>>()
              .map(PortalEpisode.fromJson)
              .toList(growable: false)
        : const <PortalEpisode>[];

    return PortalDetailResponse(
      app: json['app']?.toString() ?? '',
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      synopsis: json['synopsis']?.toString() ?? '',
      totalEpisodes: json['totalEpisodes'] is int
          ? json['totalEpisodes'] as int
          : episodes.length,
      episodes: episodes,
    );
  }
}

class PortalEpisode {
  const PortalEpisode({
    required this.id,
    required this.number,
    required this.url,
  });

  final String id;
  final int number;
  final String url;

  factory PortalEpisode.fromJson(Map<String, dynamic> json) {
    return PortalEpisode(
      id: json['id']?.toString() ?? '',
      number: json['number'] is int ? json['number'] as int : 0,
      url: json['url']?.toString() ?? '',
    );
  }
}
