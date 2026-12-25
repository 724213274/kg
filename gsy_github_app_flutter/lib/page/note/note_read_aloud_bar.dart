import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

class NoteReadAloudBar extends StatefulWidget {
  final String title;
  final String plainText;

  const new({
    super.key,
    required this.title,
    required this.plainText,
  });

  @override
  State<NoteReadAloudBar> createState() => _NoteReadAloudBarState();
}

class _NoteReadAloudBarState extends State<NoteReadAloudBar>
    with SingleTickerProviderStateMixin {
  static const List<double> _speeds = <double>[0.8, 1.0, 1.2, 1.5];

  final FlutterTts _tts = FlutterTts();
  late final AnimationController _pulseController;
  int _speedIndex = 1;
  bool _ready = false;
  bool _speaking = false;
  bool _paused = false;
  bool _busy = false;
  bool _unsupported = false;

  String get _spokenText {
    final title = widget.title.trim();
    final body = widget.plainText.trim();
    if (title.isEmpty) return body;
    if (body.isEmpty) return title;
    return '标题：$title。$body';
  }

  double get _currentSpeed => _speeds[_speedIndex];

  double get _ttsRate => 0.5 * _currentSpeed;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _initTts();
  }

  @override
  void didUpdateWidget(covariant NoteReadAloudBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldText = '${oldWidget.title}\n${oldWidget.plainText}';
    final newText = '${widget.title}\n${widget.plainText}';
    if (oldText != newText) {
      unawaited(_stop());
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    unawaited(_stopTtsSafely());
    super.dispose();
  }

  Future<void> _stopTtsSafely() async {
    try {
      await _tts.stop();
    } catch (_) {
      // TTS may be unavailable in widget tests or on devices without an engine.
    }
  }

  Future<void> _initTts() async {
    try {
      _tts.setStartHandler(() {
        if (!mounted) return;
        setState(() {
          _speaking = true;
          _paused = false;
          _unsupported = false;
        });
        _startPulse();
      });
      _tts.setCompletionHandler(() {
        if (!mounted) return;
        setState(() {
          _speaking = false;
          _paused = false;
        });
        _stopPulse();
      });
      _tts.setCancelHandler(() {
        if (!mounted) return;
        setState(() {
          _speaking = false;
          _paused = false;
        });
        _stopPulse();
      });
      _tts.setPauseHandler(() {
        if (!mounted) return;
        setState(() => _paused = true);
        _stopPulse();
      });
      _tts.setContinueHandler(() {
        if (!mounted) return;
        setState(() => _paused = false);
        _startPulse();
      });
      _tts.setErrorHandler((_) {
        if (!mounted) return;
        setState(() {
          _speaking = false;
          _paused = false;
          _unsupported = true;
        });
        _stopPulse();
      });
      await _tts.setLanguage('zh-CN');
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(_ttsRate);
      if (!mounted) return;
      setState(() => _ready = true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _ready = false;
        _unsupported = true;
      });
    }
  }

  void _startPulse() {
    if (!_pulseController.isAnimating) {
      _pulseController.repeat();
    }
  }

  void _stopPulse() {
    _pulseController.stop();
    _pulseController.value = 0;
  }

  Future<void> _toggle() async {
    if (_busy || _unsupported) return;
    final text = _spokenText;
    if (text.isEmpty) return;
    setState(() => _busy = true);
    try {
      if (_speaking && !_paused) {
        await _tts.pause();
        if (!mounted) return;
        setState(() => _paused = true);
        _stopPulse();
      } else {
        await _tts.setSpeechRate(_ttsRate);
        final result = await _tts.speak(text);
        if (!mounted) return;
        if (result != 1 && !_speaking) {
          setState(() {
            _speaking = true;
            _paused = false;
          });
          _startPulse();
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _speaking = false;
          _paused = false;
          _unsupported = true;
        });
        _stopPulse();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore platform errors while disposing or refreshing content.
    }
    if (!mounted) return;
    setState(() {
      _speaking = false;
      _paused = false;
    });
    _stopPulse();
  }

  Future<void> _cycleSpeed() async {
    if (!_ready || _unsupported) return;
    final next = (_speedIndex + 1) % _speeds.length;
    setState(() => _speedIndex = next);
    try {
      await _tts.setSpeechRate(_ttsRate);
    } catch (_) {
      // Keep the selected value in UI; the next speak call applies it again.
    }
  }

  String get _statusText {
    if (_unsupported) return '当前设备暂无可用语音引擎';
    if (!_ready) return '正在准备系统语音…';
    if (_speaking && _paused) return '已暂停 · 点击继续朗读';
    if (_speaking) return '正在朗读 · ${_currentSpeed}x';
    return '点击播放，系统语音为你朗读';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final active = _speaking || _paused;
    return Container(
      key: const ValueKey<String>('note-read-aloud-bar'),
      padding: const EdgeInsets.fromLTRB(12, 11, 10, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            palette.primarySoft,
            palette.accentSoft,
          ],
        ),
        border: Border.all(color: palette.primary.withAlpha(24)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: NoteColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: NoteMetrics.softShadow,
                ),
                child: const Icon(
                  Icons.headphones_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '朗读笔记',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 13.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _statusText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.textMuted,
                        fontSize: 10.4,
                      ),
                    ),
                  ],
                ),
              ),
              _speedButton(palette),
              const SizedBox(width: 6),
              _playButton(palette),
              if (active) ...[
                const SizedBox(width: 2),
                IconButton(
                  key: const ValueKey<String>('note-read-stop'),
                  tooltip: '停止朗读',
                  onPressed: _stop,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.stop_circle_outlined,
                    size: 22,
                    color: palette.subtext,
                  ),
                ),
              ],
            ],
          ),
          if (active) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: SizedBox(
                height: 3,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    final progress = _paused ? 0.32 : _pulseController.value;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(color: palette.primary.withAlpha(24)),
                        Align(
                          alignment: Alignment(-1 + progress * 1.7, 0),
                          child: FractionallySizedBox(
                            widthFactor: 0.32,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: <Color>[
                                    Color(0xFF7B8AFF),
                                    Color(0xFFFF8557),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _speedButton(NoteThemeData palette) {
    return GestureDetector(
      key: const ValueKey<String>('note-read-speed'),
      onTap: _cycleSpeed,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.surface.withAlpha(190),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: palette.border),
        ),
        child: Text(
          '${_currentSpeed}x',
          style: TextStyle(
            color: palette.subtext,
            fontSize: 10.6,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _playButton(NoteThemeData palette) {
    final icon = _speaking && !_paused
        ? Icons.pause_rounded
        : Icons.play_arrow_rounded;
    return GestureDetector(
      key: const ValueKey<String>('note-read-toggle'),
      behavior: HitTestBehavior.opaque,
      onTap: _busy || _unsupported ? null : _toggle,
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: _unsupported
              ? null
              : NoteColors.primaryGradient,
          color: _unsupported ? palette.border : null,
          shape: BoxShape.circle,
          boxShadow: _unsupported ? null : NoteMetrics.softShadow,
        ),
        child: _busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(
                icon,
                size: 21,
                color: _unsupported ? palette.textMuted : Colors.white,
              ),
      ),
    );
  }
}
