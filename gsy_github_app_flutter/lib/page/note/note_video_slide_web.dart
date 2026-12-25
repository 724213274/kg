import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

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
  late final String _viewType;
  late final web.HTMLVideoElement _video;
  Timer? _timer;
  Timer? _hideTimer;
  bool _playing = false;
  bool _controlsVisible = true;
  double _speed = 1;
  double _position = 0;
  double _duration = 0;

  @override
  void initState() {
    super.initState();
    _viewType = 'note-video-${identityHashCode(this)}';
    _video = web.HTMLVideoElement()
      ..src = widget.url
      ..controls = false
      ..preload = 'auto'
      ..playsInline = true
      ..loop = true
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.objectFit = 'contain'
      ..style.backgroundColor = 'black';
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => _video,
    );
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      final duration = _video.duration;
      final total = duration.isFinite && duration > 0 ? duration : 0.0;
      final position = _video.currentTime.clamp(0.0, total).toDouble();
      final inFullscreen = web.document.fullscreenElement != null;
      final playing = !_video.paused;
      final startedPlaying = playing && !_playing;
      final paused = !playing && _playing;
      _video.controls = inFullscreen;
      setState(() {
        _playing = playing;
        _duration = total;
        _position = position;
        if (paused) _controlsVisible = true;
      });
      if (startedPlaying) _scheduleControlsHide();
      if (paused) _hideTimer?.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _togglePlayback() {
    if (_video.paused) {
      _video.play().toDart.ignore();
      setState(() {
        _playing = true;
        _controlsVisible = true;
      });
      _scheduleControlsHide();
    } else {
      _video.pause();
      _hideTimer?.cancel();
      setState(() {
        _playing = false;
        _controlsVisible = true;
      });
    }
  }

  void _seek(double value) {
    _video.currentTime = value;
    _showControls();
  }

  void _showControls() {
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
    _video.playbackRate = value;
    setState(() => _speed = value);
    _showControls();
  }

  void _toggleFullscreen() {
    if (web.document.fullscreenElement == null) {
      _showControls();
      _video.controls = true;
      _video.play().toDart.ignore();
      _video.requestFullscreen().toDart.ignore();
    } else {
      _showControls();
      web.document.exitFullscreen().toDart.ignore();
      _video.controls = false;
    }
  }

  String _timeText(double seconds) {
    final value = seconds.isFinite ? seconds.floor() : 0;
    final minutes = value ~/ 60;
    final rest = value % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        HtmlElementView(viewType: _viewType),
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
                    onTap: _togglePlayback,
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
                    color: Colors.white.withAlpha(24),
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
                            onTap: _togglePlayback,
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
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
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
                              child: const Icon(
                                Icons.fullscreen_rounded,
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
