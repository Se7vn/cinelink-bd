import 'dart:async';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../state/app_controller.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({
    super.key,
    required this.controller,
    required this.mediaId,
    required this.title,
    required this.videoUrl,
    this.backupUrl,
    this.isLocalFile = false,
    this.subtitle,
  });

  final AppController controller;
  final String mediaId;
  final String title;
  final String videoUrl;
  final String? backupUrl;
  final bool isLocalFile;
  final String? subtitle;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _player;
  bool _initialized = false;
  bool _hasError = false;
  String? _errorDetail;
  bool _showControls = true;
  bool _isFullscreen = false;
  bool _coverFit = false;
  double _speed = 1.0;
  bool _usingBackup = false;
  Timer? _hideTimer;
  Timer? _saveTimer;

  static const _speeds = [0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _initPlayer(widget.videoUrl);
  }

  Future<void> _initPlayer(String targetUrl) async {
    setState(() {
      _initialized = false;
      _hasError = false;
      _errorDetail = null;
    });

    final old = _player;
    _player = null;
    await old?.dispose();

    try {
      final VideoPlayerController ctrl;
      if (widget.isLocalFile) {
        ctrl = VideoPlayerController.file(File(targetUrl));
      } else {
        ctrl = VideoPlayerController.networkUrl(
          Uri.parse(targetUrl),
          httpHeaders: const {'User-Agent': 'CineLinkBD/1.0 (Android)'},
        );
      }

      await ctrl.initialize();
      final savedSec = widget.controller.savedPositionSeconds(widget.mediaId);
      if (savedSec > 5 && savedSec < ctrl.value.duration.inSeconds - 10) {
        await ctrl.seekTo(Duration(seconds: savedSec));
      }
      await ctrl.setPlaybackSpeed(_speed);
      await ctrl.play();

      if (!mounted) {
        await ctrl.dispose();
        return;
      }

      ctrl.addListener(_onPlayerUpdate);
      setState(() {
        _player = ctrl;
        _initialized = true;
      });
      _scheduleHideControls();
      _saveTimer?.cancel();
      _saveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        final p = _player;
        if (p != null && p.value.isInitialized) {
          widget.controller.savePositionSeconds(
            widget.mediaId,
            p.value.position.inSeconds,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _errorDetail = e.toString();
      });
    }
  }

  void _onPlayerUpdate() {
    if (mounted) setState(() {});
  }

  void _scheduleHideControls() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && (_player?.value.isPlaying ?? false)) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _scheduleHideControls();
  }

  Future<void> _togglePlayPause() async {
    final p = _player;
    if (p == null) return;
    if (p.value.isPlaying) {
      await p.pause();
      _hideTimer?.cancel();
    } else {
      await p.play();
      _scheduleHideControls();
    }
    if (mounted) setState(() {});
  }

  Future<void> _seekBy(int seconds) async {
    final p = _player;
    if (p == null || !p.value.isInitialized) return;
    final current = p.value.position;
    final total = p.value.duration;
    var next = current + Duration(seconds: seconds);
    if (next < Duration.zero) next = Duration.zero;
    if (next > total) next = total;
    await p.seekTo(next);
    _scheduleHideControls();
  }

  Future<void> _cycleSpeed() async {
    final idx = _speeds.indexOf(_speed);
    final next = _speeds[(idx + 1) % _speeds.length];
    _speed = next;
    await _player?.setPlaybackSpeed(next);
    if (mounted) setState(() {});
    _scheduleHideControls();
  }

  Future<void> _toggleFullscreen() async {
    _isFullscreen = !_isFullscreen;
    if (_isFullscreen) {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _saveTimer?.cancel();
    final p = _player;
    if (p != null && p.value.isInitialized) {
      widget.controller.savePositionSeconds(
        widget.mediaId,
        p.value.position.inSeconds,
      );
    }
    p?.removeListener(_onPlayerUpdate);
    p?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (h > 0) return '$h:$m:$s';
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.s;
    final p = _player;
    final pos = p?.value.position ?? Duration.zero;
    final dur = p?.value.duration ?? Duration.zero;
    final isPlaying = p?.value.isPlaying ?? false;
    final isBuffering = p?.value.isBuffering ?? false;
    final sliderMax = dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;
    final sliderVal = pos.inMilliseconds.toDouble().clamp(0.0, sliderMax);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && _isFullscreen) {
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
          SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          top: !_isFullscreen,
          bottom: !_isFullscreen,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleControls,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Video Surface
                if (_initialized && p != null)
                  Center(
                    child: _coverFit
                        ? SizedBox.expand(
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: p.value.size.width > 0
                                    ? p.value.size.width
                                    : 16,
                                height: p.value.size.height > 0
                                    ? p.value.size.height
                                    : 9,
                                child: VideoPlayer(p),
                              ),
                            ),
                          )
                        : AspectRatio(
                            aspectRatio: p.value.aspectRatio > 0
                                ? p.value.aspectRatio
                                : 16 / 9,
                            child: VideoPlayer(p),
                          ),
                  )
                else if (_hasError)
                  _buildErrorState(s)
                else
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: Color(0xFFE11D48),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          s.loadingVideo,
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Buffering spinner overlay
                if (_initialized && isBuffering)
                  const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE11D48),
                      strokeWidth: 3,
                    ),
                  ),

                // Controls Overlay
                if (_showControls || _hasError || !_initialized)
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xB8000000),
                          Colors.transparent,
                          Colors.transparent,
                          Color(0xCC000000),
                        ],
                      ),
                    ),
                  ),

                // Top bar
                if (_showControls || _hasError || !_initialized)
                  Positioned(
                    top: 6,
                    left: 8,
                    right: 12,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (widget.subtitle != null)
                                Text(
                                  widget.subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 11.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (_initialized)
                          TextButton.icon(
                            onPressed: _cycleSpeed,
                            icon: const Icon(
                              Icons.speed_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            label: Text(
                              '${_speed}x',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (_initialized)
                          IconButton(
                            tooltip: 'Fit / Fill',
                            icon: Icon(
                              _coverFit
                                  ? Icons.fit_screen_rounded
                                  : Icons.aspect_ratio_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              setState(() => _coverFit = !_coverFit);
                              _scheduleHideControls();
                            },
                          ),
                      ],
                    ),
                  ),

                // Center Play / Seek buttons
                if (_initialized && _showControls)
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _circleIconBtn(
                          Icons.replay_10_rounded,
                          () => _seekBy(-10),
                          size: 32,
                        ),
                        const SizedBox(width: 24),
                        Material(
                          color: const Color(0xFFE11D48),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _togglePlayPause,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Icon(
                                isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 38,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        _circleIconBtn(
                          Icons.forward_10_rounded,
                          () => _seekBy(10),
                          size: 32,
                        ),
                      ],
                    ),
                  ),

                // Bottom seekbar
                if (_initialized && _showControls)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3.5,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 7,
                            ),
                            activeTrackColor: const Color(0xFFE11D48),
                            inactiveTrackColor: const Color(0x55FFFFFF),
                            thumbColor: const Color(0xFFE11D48),
                            overlayColor: const Color(0x33E11D48),
                          ),
                          child: Slider(
                            value: sliderVal,
                            min: 0,
                            max: sliderMax,
                            onChanged: (v) {
                              p?.seekTo(Duration(milliseconds: v.toInt()));
                            },
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_fmt(pos)} / ${_fmt(dur)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Row(
                              children: [
                                if (widget.backupUrl != null && !_usingBackup)
                                  TextButton(
                                    onPressed: () {
                                      _usingBackup = true;
                                      _initPlayer(widget.backupUrl!);
                                    },
                                    child: Text(
                                      s.tryBackup,
                                      style: const TextStyle(
                                        color: Color(0xFFF59E0B),
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                IconButton(
                                  icon: Icon(
                                    _isFullscreen
                                        ? Icons.fullscreen_exit_rounded
                                        : Icons.fullscreen_rounded,
                                    color: Colors.white,
                                  ),
                                  onPressed: _toggleFullscreen,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _circleIconBtn(IconData icon, VoidCallback onTap, {double size = 28}) {
    return Material(
      color: const Color(0x66000000),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: Colors.white, size: size),
        ),
      ),
    );
  }

  Widget _buildErrorState(dynamic s) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFE11D48),
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              s.videoErrorTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (_errorDetail != null) ...[
              const SizedBox(height: 6),
              Text(
                _errorDetail!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11.5,
                ),
              ),
            ],
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE11D48),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _initPlayer(
                    _usingBackup && widget.backupUrl != null
                        ? widget.backupUrl!
                        : widget.videoUrl,
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(s.retry),
                ),
                if (widget.backupUrl != null && !_usingBackup)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF59E0B),
                      side: const BorderSide(color: Color(0xFFF59E0B)),
                    ),
                    onPressed: () {
                      _usingBackup = true;
                      _initPlayer(widget.backupUrl!);
                    },
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: Text(s.tryBackup),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
