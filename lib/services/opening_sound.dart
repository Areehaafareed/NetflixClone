import 'package:video_player/video_player.dart';

/// The short sound that goes with the opening animation. It is made to the
/// animation's timing, so both have to start together.
///
/// A device that can't play it just gets a silent opening.
class OpeningSound {
  final _player = VideoPlayerController.asset(
    "assets/audio/opening.m4a",
    // Don't stop music that is already playing.
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
  );

  bool _loaded = false;

  Future<void> load() async {
    try {
      await _player.initialize();
      await _player.setVolume(0.8);
      _loaded = true;
    } catch (_) {
      // No player on this device.
    }
  }

  Future<void> play({Duration from = Duration.zero}) async {
    if (!_loaded) return;
    try {
      if (from > Duration.zero) await _player.seekTo(from);
      await _player.play();
    } catch (_) {
      // Browsers refuse sound before the first tap.
    }
  }

  void dispose() => _player.dispose();
}
