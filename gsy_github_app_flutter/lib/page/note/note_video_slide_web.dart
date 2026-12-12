import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class NoteVideoSlide extends StatefulWidget {
  final String url;

  const new({super.key, required this.url});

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
                width: 64,
                height: 64,
                child: Material(
                  color: const Color(0x99000000),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _togglePlayback,
                    child: Center(
                      child: Icon(
                        _playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 38,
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
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      _timeText(_position),
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 5,
                          ),
                          overlayShape: SliderComponentShape.noOverlay,
                          activeTrackColor: Colors.white,
                          inactiveTrackColor: Colors.white38,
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
                    ),
                    Text(
                      _timeText(_duration),
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                    PopupMenuButton<double>(
                      tooltip: '倍速',
                      initialValue: _speed,
                      onSelected: _changeSpeed,
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 0.5, child: Text('0.5x')),
                        PopupMenuItem(value: 0.75, child: Text('0.75x')),
                        PopupMenuItem(value: 1.0, child: Text('1.0x')),
                        PopupMenuItem(value: 1.25, child: Text('1.25x')),
                        PopupMenuItem(value: 1.5, child: Text('1.5x')),
                        PopupMenuItem(value: 2.0, child: Text('2.0x')),
                      ],
                      child: SizedBox(
                        width: 42,
                        height: 40,
                        child: Center(
                          child: Text(
                            '${_speed}x',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: '全屏',
                      onPressed: _toggleFullscreen,
                      icon: const Icon(
                        Icons.fullscreen_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
