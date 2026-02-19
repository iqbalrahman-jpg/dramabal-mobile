import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

import '../config/app_config.dart';
import 'dashboard_api.dart';
import 'portal_detail_response.dart';

class EpisodePlayerPage extends StatefulWidget {
  const EpisodePlayerPage({
    required this.config,
    required this.portalName,
    required this.episodes,
    required this.initialIndex,
    super.key,
  });

  final AppConfig config;
  final String portalName;
  final List<PortalEpisode> episodes;
  final int initialIndex;

  @override
  State<EpisodePlayerPage> createState() => _EpisodePlayerPageState();
}

class _EpisodePlayerPageState extends State<EpisodePlayerPage> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final episodes = widget.episodes;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          itemCount: episodes.length,
          onPageChanged: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          itemBuilder: (context, index) {
            final episode = episodes[index];
            return _EpisodePlayerItem(
              config: widget.config,
              portalName: widget.portalName,
              episode: episode,
              isActive: index == _currentIndex,
            );
          },
        ),
      ),
    );
  }
}

class _EpisodePlayerItem extends StatefulWidget {
  const _EpisodePlayerItem({
    required this.config,
    required this.portalName,
    required this.episode,
    required this.isActive,
  });

  final AppConfig config;
  final String portalName;
  final PortalEpisode episode;
  final bool isActive;

  @override
  State<_EpisodePlayerItem> createState() => _EpisodePlayerItemState();
}

class _EpisodePlayerItemState extends State<_EpisodePlayerItem> {
  VideoPlayerController? _controller;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void didUpdateWidget(covariant _EpisodePlayerItem oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller?.play();
      } else {
        _controller?.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final initialUrl = widget.episode.url.trim();
      String subtitleUrl = '';

      try {
        final episodeData = await DashboardApi(
          widget.config.baseUrl,
        ).fetchEpisodeUrl(widget.portalName, widget.episode.id);
        subtitleUrl = episodeData.subtitle.trim();

        final episodeUrl = episodeData.url.trim();
        if (episodeUrl.isNotEmpty) {
          final controller = await _createController(episodeUrl, subtitleUrl);
          if (!mounted) {
            controller.dispose();
            return;
          }
          _attachController(controller);
          return;
        }
      } catch (_) {
        // Continue with fallback to episode URL from detail payload.
      }

      if (initialUrl.isNotEmpty) {
        try {
          final controller = await _createController(initialUrl, subtitleUrl);
          if (!mounted) {
            controller.dispose();
            return;
          }
          _attachController(controller);
          return;
        } catch (_) {
          // If inline URL fails, retry endpoint once.
        }
      }

      final response = await DashboardApi(
        widget.config.baseUrl,
      ).fetchEpisodeUrl(widget.portalName, widget.episode.id);
      final fallbackUrl = response.url.trim();
      if (fallbackUrl.isEmpty) {
        throw Exception('Episode URL is empty');
      }
      subtitleUrl = response.subtitle.trim();

      final controller = await _createController(fallbackUrl, subtitleUrl);
      if (!mounted) {
        controller.dispose();
        return;
      }

      _attachController(controller);
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _error = 'Failed to play episode: $e';
      });
    }
  }

  Future<VideoPlayerController> _createController(
    String url,
    String subtitleUrl,
  ) async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    await controller.initialize().timeout(const Duration(seconds: 20));
    if (subtitleUrl.isNotEmpty) {
      try {
        final subtitleResponse = await http
            .get(Uri.parse(subtitleUrl))
            .timeout(const Duration(seconds: 15));
        if (subtitleResponse.statusCode >= 200 &&
            subtitleResponse.statusCode < 300) {
          await controller.setClosedCaptionFile(
            Future<ClosedCaptionFile>.value(
              SubRipCaptionFile(subtitleResponse.body),
            ),
          );
        }
      } catch (_) {
        // Subtitle loading failure should not block video playback.
      }
    }
    await controller.setLooping(true);
    if (widget.isActive) {
      await controller.play();
    }
    return controller;
  }

  void _attachController(VideoPlayerController controller) {
    _controller?.dispose();
    setState(() {
      _controller = controller;
      _isLoading = false;
      _error = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildScaffold(const Center(child: CircularProgressIndicator()));
    }

    if (_error.isNotEmpty || _controller == null) {
      return _buildScaffold(
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error.isEmpty ? 'Failed to play video' : _error),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _initialize,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final controller = _controller!;
    return _buildScaffold(
      ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (context, value, child) {
          return Stack(
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: value.aspectRatio == 0
                      ? 16 / 9
                      : value.aspectRatio,
                  child: VideoPlayer(controller),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 60,
                child: ClosedCaption(
                  text: value.caption.text,
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    backgroundColor: Colors.black87,
                  ),
                ),
              ),
              Positioned(
                left: 16,
                bottom: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Episode ${widget.episode.number}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScaffold(Widget child) {
    return SizedBox.expand(child: child);
  }
}
