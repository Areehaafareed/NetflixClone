import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/common/utils.dart';
import 'package:netflix_app/model/free_title.dart';
import 'package:netflix_app/model/plan.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/services/watch_progress_service.dart';
import 'package:netflix_app/widgets/status_views.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Full-screen player for the free films and series. It resumes where the
/// profile stopped and keeps the picture within the plan's quality.
class PlayerScreen extends StatefulWidget {
  final FreeTitle title;
  final int episode;

  const PlayerScreen({super.key, required this.title, required this.episode});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with WidgetsBindingObserver {
  static const _skip = Duration(seconds: 10);
  static const _saveEvery = Duration(seconds: 15);

  final _progress = WatchProgressService.instance;

  late int _episode = widget.episode;
  late List<VideoQuality> _qualities;
  late VideoQuality _quality;

  VideoPlayerController? _controller;
  bool _failed = false;
  bool _ended = false;
  bool _showControls = true;
  double? _dragging;
  Timer? _hideTimer;
  Timer? _saveTimer;

  /// Goes up with every new video, so a slow old one can't replace it.
  int _loadId = 0;

  FreeVideo get _video => widget.title.episodes[_episode];
  Duration get _savedPosition {
    final saved = _progress.find(widget.title.movie);
    return saved?.episode == _episode ? saved!.position : Duration.zero;
  }

  bool get _hasNext => _episode + 1 < widget.title.episodes.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    WakelockPlus.enable().ignore();
    _saveTimer = Timer.periodic(_saveEvery, (_) {
      if (_controller?.value.isPlaying ?? false) _save();
    });

    _openEpisode(_episode, startAt: _savedPosition);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _saveTimer?.cancel();
    _save();
    _controller?.removeListener(_onVideoChanged);
    _controller?.dispose();
    WakelockPlus.disable().ignore();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _controller?.pause();
      _save();
    }
  }

  void _openEpisode(int episode, {Duration startAt = Duration.zero}) {
    _episode = episode;
    _qualities = _video.qualitiesFor(Session.instance.plan);
    _load(_qualities.first, startAt);
  }

  Future<void> _load(VideoQuality quality, Duration startAt) async {
    final id = ++_loadId;
    final old = _controller;
    old?.removeListener(_onVideoChanged);
    setState(() {
      _controller = null;
      _quality = quality;
      _failed = false;
      _ended = false;
    });
    await old?.dispose();

    final next = VideoPlayerController.networkUrl(
      Uri.parse(_video.files[quality]!),
      // The opening sound lets other audio play on; a film should not.
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
    );
    try {
      await next.initialize();
      if (startAt > Duration.zero) await next.seekTo(startAt);
    } catch (_) {
      await next.dispose();
      if (!mounted || id != _loadId) return;
      // Some phones can't play the highest quality, so try the one below it.
      final lower = _qualities.indexOf(quality) + 1;
      if (lower < _qualities.length) return _load(_qualities[lower], startAt);
      setState(() => _failed = true);
      return;
    }
    if (!mounted || id != _loadId) {
      await next.dispose();
      return;
    }
    next.addListener(_onVideoChanged);
    setState(() => _controller = next);
    await next.play();
    _hideSoon();
  }

  void _onVideoChanged() {
    final value = _controller?.value;
    if (value == null) return;
    if (value.hasError && !_failed) {
      setState(() => _failed = true);
    } else if (value.isCompleted && !_ended) {
      _ended = true;
      _save();
      if (_hasNext) {
        _openEpisode(_episode + 1);
      } else {
        setState(() => _showControls = true);
      }
    }
  }

  void _save() {
    final value = _controller?.value;
    if (value == null || !value.isInitialized) return;
    _progress
        .record(widget.title, _episode, value.position, value.duration)
        .ignore();
  }

  void _playNext() {
    _save();
    _openEpisode(_episode + 1);
  }

  void _togglePlay() {
    final controller = _controller!;
    if (controller.value.isPlaying) {
      controller.pause();
      _save();
      _hideTimer?.cancel();
    } else {
      _ended = false;
      controller.play();
      _hideSoon();
    }
  }

  void _seek(Duration position) {
    final controller = _controller!;
    final length = controller.value.duration;
    controller.seekTo(
      position < Duration.zero
          ? Duration.zero
          : position > length
              ? length
              : position,
    );
    _ended = false;
    _hideSoon();
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _hideSoon();
  }

  void _hideSoon() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      final playing = _controller?.value.isPlaying ?? false;
      if (mounted && playing && _dragging == null) {
        setState(() => _showControls = false);
      }
    });
  }

  Future<void> _pickQuality() async {
    final all = _video.files.keys.toList()
      ..sort((a, b) => b.index.compareTo(a.index));
    final picked = await showModalBottomSheet<VideoQuality>(
      context: context,
      backgroundColor: AppColors.cardBg,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final q in all)
                ListTile(
                  enabled: _qualities.contains(q),
                  leading: Icon(
                    q == _quality
                        ? Icons.check
                        : _qualities.contains(q)
                            ? null
                            : Icons.lock,
                  ),
                  title: Text(q.label),
                  subtitle: _qualities.contains(q)
                      ? null
                      : Text("Not in ${Session.instance.plan.label}"),
                  onTap: () => Navigator.pop(context, q),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == _quality || !mounted) return;
    await _load(picked, _controller?.value.position ?? Duration.zero);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_failed)
            ErrorView(
              message: "Couldn't play this video. Check your connection.",
              onRetry: () =>
                  _openEpisode(_episode, startAt: _savedPosition),
            )
          else if (controller == null)
            const LoadingView()
          else ...[
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggleControls,
            ),
            IgnorePointer(
              ignoring: !_showControls,
              child: AnimatedOpacity(
                opacity: _showControls ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: controller,
                  builder: (context, value, _) => _controls(value),
                ),
              ),
            ),
          ],
          // Stays reachable while a video loads or fails.
          if (_showControls || controller == null || _failed)
            SafeArea(child: Align(alignment: Alignment.topLeft, child: _top())),
        ],
      ),
    );
  }

  Widget _top() {
    final series = widget.title.isSeries;
    return Row(
      children: [
        IconButton(
          tooltip: "Back",
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: Text(
            series
                ? "${widget.title.movie.title}: ${_video.title}"
                : _video.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: _controller == null ? null : _pickQuality,
          icon: const Icon(Icons.high_quality),
          label: Text(_quality.label),
        ),
      ],
    );
  }

  Widget _controls(VideoPlayerValue value) {
    final length = value.duration.inMilliseconds.toDouble();
    final position = (_dragging ?? value.position.inMilliseconds.toDouble())
        .clamp(0.0, length);

    return ColoredBox(
      color: Colors.black45,
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _roundButton(
                  "Back 10 seconds",
                  Icons.replay_10,
                  () => _seek(value.position - _skip),
                ),
                const SizedBox(width: 36),
                value.isBuffering
                    ? const SizedBox.square(
                        dimension: 72,
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : _roundButton(
                        value.isPlaying ? "Pause" : "Play",
                        value.isPlaying ? Icons.pause : Icons.play_arrow,
                        _togglePlay,
                        size: 56,
                      ),
                const SizedBox(width: 36),
                _roundButton(
                  "Forward 10 seconds",
                  Icons.forward_10,
                  () => _seek(value.position + _skip),
                ),
              ],
            ),
            const Spacer(),
            // Very large times would leave no room for the slider.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      formatClock(Duration(milliseconds: position.round())),
                      style: const TextStyle(color: Colors.white),
                    ),
                    Expanded(
                      child: Slider(
                        max: length == 0 ? 1 : length,
                        value: position,
                        semanticFormatterCallback: (v) =>
                            formatClock(Duration(milliseconds: v.round())),
                        onChanged: (v) => setState(() => _dragging = v),
                        onChangeEnd: (v) {
                          setState(() => _dragging = null);
                          _seek(Duration(milliseconds: v.round()));
                        },
                      ),
                    ),
                    Text(
                      formatClock(value.duration),
                      style: const TextStyle(color: Colors.white),
                    ),
                    if (_hasNext)
                      IconButton(
                        tooltip: "Next episode",
                        color: Colors.white,
                        icon: const Icon(Icons.skip_next),
                        onPressed: _playNext,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _roundButton(
    String tooltip,
    IconData icon,
    VoidCallback onPressed, {
    double size = 38,
  }) =>
      IconButton(
        tooltip: tooltip,
        iconSize: size,
        color: Colors.white,
        icon: Icon(icon),
        onPressed: onPressed,
      );
}
