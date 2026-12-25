import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:video_player/video_player.dart';

class NoteVideoSlide extends StatefulWidget {
  final String url;
  final VoidCallback? onToggleFullscreen;
  final bool isFullscreen;

  const new({
    super.key,
    required this.url,
    this.onToggleFullscreen,
    this.isFullscreen = false,
  });

  @override
  State<NoteVideoSlide> createState() => _NoteVideoSlideState();
}

class _NoteVideoSlideState extends State<NoteVideoSlide> {
  VideoPlayerController? _controller;
  Timer? _timer;
  Timer? _hideTimer;
  bool _failed = false;
  bool _playing = false;
  bool _controlsVisible = true;
  double _speed = 1;
  double _position = 0;
  double _duration = 0;

  @override
  void initState() {
    super.initState();
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = controller;
    _initialize(controller);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      final value = controller.value;
      if (value.hasError) {
        _timer?.cancel();
        _hideTimer?.cancel();
        setState(() => _failed = true);
        return;
      }
      if (!value.isInitialized) return;
      final total = value.duration.inMilliseconds / 1000.0;
      final position = (value.position.inMilliseconds / 1000.0).clamp(
        0.0,
        total > 0 ? total : 0.0,
      );
      final playing = value.isPlaying;
      final paused = !playing && _playing;
      setState(() {
        _playing = playing;
        _duration = total;
        _position = position;
        if (paused) _controlsVisible = true;
      });
      if (paused) {
        _hideTimer?.cancel();
      }
    });
  }

  Future<void> _initialize(VideoPlayerController controller) async {
    try {
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {});
    } catch (_) {
      await controller.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hideTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      controller.pause();
      _hideTimer?.cancel();
      setState(() {
        _playing = false;
        _controlsVisible = true;
      });
    } else {
      controller.play();
      setState(() {
        _playing = true;
        _controlsVisible = true;
      });
      _scheduleControlsHide();
    }
  }

  void _seek(double value) {
    final controller = _controller;
    if (controller == null) return;
    controller.seekTo(Duration(milliseconds: (value * 1000).round()));
    setState(() => _position = value);
    _showControls();
  }

  void _showControls() {
    if (!mounted) return;
    setState(() => _controlsVisible = true);
    if (_playing) _scheduleControlsHide();
  }

  void _scheduleControlsHide() {
    _hideTimer?.cancel();
    if (!_playing) return;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _playing) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _changeSpeed(double value) {
    _controller?.setPlaybackSpeed(value);
    setState(() => _speed = value);
    _showControls();
  }

  void _toggleFullscreen() {
    _showControls();
    final callback = widget.onToggleFullscreen;
    if (callback != null) {
      callback();
      return;
    }
    _openFullscreenPage();
  }

  Future<void> _openFullscreenPage() async {
    final controller = _controller;
    if (controller != null && controller.value.isPlaying) {
      await controller.pause();
      if (mounted) setState(() => _playing = false);
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _FullscreenVideoPage(url: widget.url),
      ),
    );
  }

  String _timeText(double seconds) {
    final value = seconds.isFinite ? seconds.floor() : 0;
    final minutes = value ~/ 60;
    final rest = value % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    if (_failed || controller.value.hasError) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(
          child: Icon(
            Icons.videocam_off_outlined,
            color: Colors.white,
            size: 48,
          ),
        ),
      );
    }

    final initialized = controller.value.isInitialized;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: Colors.black,
          child: initialized
              ? FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                )
              : const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
        ),
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showControls,
          ),
        ),
        AnimatedOpacity(
          opacity: _controlsVisible ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: IgnorePointer(
            ignoring: !_controlsVisible,
            child: Center(
              child: SizedBox(
                width: 66,
                height: 66,
                child: Material(
                  color: Colors.white.withAlpha(246),
                  shape: const CircleBorder(),
                  elevation: 12,
                  shadowColor: const Color(0x470F143C),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: initialized ? _togglePlayback : null,
                    child: Center(
                      child: Icon(
                        _playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: NoteColors.primary,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedOpacity(
            opacity: _controlsVisible ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: IgnorePointer(
              ignoring: !_controlsVisible,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  decoration: BoxDecoration(
                    color: const Color(0xCC1A1F36),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withAlpha(33)),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x47000000),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 4,
                          ),
                          overlayShape: SliderComponentShape.noOverlay,
                          activeTrackColor: const Color(0xFF8C78FF),
                          inactiveTrackColor: Colors.white.withAlpha(46),
                          thumbColor: Colors.white,
                        ),
                        child: Slider(
                          min: 0,
                          max: _duration <= 0 ? 1 : _duration,
                          value: _position.clamp(
                            0.0,
                            _duration <= 0 ? 1 : _duration,
                          ),
                          onChanged: _duration <= 0 ? null : _seek,
                        ),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: initialized ? _togglePlayback : null,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(26),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _playing
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${_timeText(_position)} / ${_timeText(_duration)}',
                            style: const TextStyle(
                              color: Color(0xC7FFFFFF),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          PopupMenuButton<double>(
                            tooltip: '倍速',
                            initialValue: _speed,
                            onSelected: _changeSpeed,
                            color: const Color(0xFF121734),
                            surfaceTintColor: Colors.transparent,
                            elevation: 12,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: Colors.white.withAlpha(41),
                              ),
                            ),
                            itemBuilder: (context) => <PopupMenuEntry<double>>[
                              const PopupMenuItem<double>(
                                enabled: false,
                                height: 28,
                                padding: EdgeInsets.symmetric(horizontal: 9),
                                child: Text(
                                  '播放速度',
                                  style: TextStyle(
                                    color: Color(0x8CFFFFFF),
                                    fontSize: 10.2,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              for (final speed in const <double>[
                                0.75,
                                1.0,
                                1.25,
                                1.5,
                                2.0,
                              ])
                                PopupMenuItem<double>(
                                  value: speed,
                                  height: 34,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                  ),
                                  child: SizedBox(
                                    width: 92,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${speed}x',
                                          style: TextStyle(
                                            color: (speed - _speed).abs() < 0.01
                                                ? Colors.white
                                                : Colors.white.withAlpha(210),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if ((speed - _speed).abs() < 0.01)
                                          const Icon(
                                            Icons.check_rounded,
                                            color: Color(0xFFFFB56B),
                                            size: 14,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                            child: Container(
                              height: 28,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(20),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.white.withAlpha(46),
                                ),
                              ),
                              child: Text(
                                '${_speed}x',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.4,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: _toggleFullscreen,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(20),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                widget.isFullscreen
                                    ? Icons.fullscreen_exit_rounded
                                    : Icons.fullscreen_rounded,
                                color: Colors.white,
                                size: 17,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FullscreenVideoPage extends StatefulWidget {
  final String url;

  const new({required this.url});

  @override
  State<_FullscreenVideoPage> createState() => _FullscreenVideoPageState();
}

class _FullscreenVideoPageState extends State<_FullscreenVideoPage> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          NoteVideoSlide(
            url: widget.url,
            isFullscreen: true,
            onToggleFullscreen: () => Navigator.of(context).maybePop(),
          ),
          const Positioned(left: 8, top: 4, child: _FullscreenCloseButton()),
        ],
      ),
    );
  }
}

class _FullscreenCloseButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: '关闭',
      onPressed: () => Navigator.of(context).maybePop(),
      icon: const Icon(Icons.close_rounded, color: Colors.white, size: 30),
    );
  }
}
