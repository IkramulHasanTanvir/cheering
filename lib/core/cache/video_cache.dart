import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:video_player/video_player.dart';

/// Keeps downloaded videos on disk so a reel is downloaded once, not on every
/// app open (`video_player` itself has no disk cache).
class VideoCache {
  VideoCache._();

  static final CacheManager _manager = CacheManager(
    Config(
      'video_cache',
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 30,
    ),
  );

  /// Plays from disk when cached; otherwise downloads the file once and plays
  /// it from disk. Falls back to streaming if the download fails.
  static Future<VideoPlayerController> controllerFor(
    String url, {
    VideoPlayerOptions? options,
  }) async {
    try {
      final file = await _manager.getSingleFile(url);
      return VideoPlayerController.file(file, videoPlayerOptions: options);
    } catch (e) {
      debugPrint('VideoCache: download failed, streaming instead - $e');
      return VideoPlayerController.networkUrl(
        Uri.parse(url),
        videoPlayerOptions: options,
      );
    }
  }
}
