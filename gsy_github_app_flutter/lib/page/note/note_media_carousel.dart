import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note_api.dart';
import 'note_video_slide.dart';

class NoteMediaCarousel extends StatefulWidget {
  final List<RenrenNoteMedia> media;
  final VoidCallback? onBack;
  final VoidCallback? onBookmark;
  final VoidCallback? onMore;
  final bool isFavorite;

  const new({
    super.key,
    required this.media,
    this.onBack,
    this.onBookmark,
    this.onMore,
    this.isFavorite = false,
  });

  @override
  State<NoteMediaCarousel> createState() => _NoteMediaCarouselState();
}

class _NoteMediaCarouselState extends State<NoteMediaCarousel> {
  late final PageController _controller;
  int _index = 0;
  double _dragDistance = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _jumpTo(int index) {
    if (index < 0 || index >= widget.media.length) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _finishHorizontalDrag(DragEndDetails details) {
    if (widget.media.length <= 1) return;
    final velocity = details.primaryVelocity ?? 0;
    final distance = _dragDistance.abs() > 20
        ? _dragDistance
        : velocity.abs() > 80
        ? -velocity
        : 0.0;
    _dragDistance = 0;
    if (distance.abs() < 20) return;
    final direction = distance < 0 ? 1 : -1;
    _jumpTo((_index + direction).clamp(0, widget.media.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.media.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final mediaHeight = constraints.maxWidth / (8 / 5);
        final current = widget.media[_index.clamp(0, widget.media.length - 1)];
        final isVideo = current.type == 'video';
        final images = widget.media
            .where((item) => item.type != 'video')
            .toList(growable: false);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: mediaHeight,
              width: constraints.maxWidth,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: ColoredBox(
                  color: NoteColors.mediaBackdrop,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PageView.builder(
                        controller: _controller,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: widget.media.length,
                        onPageChanged: (value) =>
                            setState(() => _index = value),
                        itemBuilder: (context, index) {
                          final item = widget.media[index];
                          final content = item.type == 'video'
                              ? _VideoPoster(
                                  onTap: () => _openVideo(item),
                                  poster: item.poster,
                                  duration: item.duration,
                                )
                              : _ImageSlide(
                                  url: item.url,
                                  onTap: () => _openImages(
                                    images,
                                    images.indexWhere((e) => e == item),
                                  ),
                                );
                          return GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onHorizontalDragStart: (_) => _dragDistance = 0,
                            onHorizontalDragUpdate: (details) {
                              _dragDistance += details.delta.dx;
                            },
                            onHorizontalDragEnd: _finishHorizontalDrag,
                            child: content,
                          );
                        },
                      ),
                      Positioned(
                        left: 14,
                        right: 14,
                        top: 14,
                        child: Row(
                          children: [
                            _GlassButton(
                              tooltip: '返回',
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap:
                                  widget.onBack ??
                                  () => Navigator.of(context).maybePop(),
                            ),
                            const Spacer(),
                            _GlassButton(
                              tooltip: '收藏',
                              icon: widget.isFavorite
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              onTap: widget.onBookmark,
                            ),
                            const SizedBox(width: 8),
                            _GlassButton(
                              tooltip: '更多',
                              icon: Icons.more_horiz_rounded,
                              onTap: widget.onMore,
                            ),
                          ],
                        ),
                      ),
                      if (isVideo)
                        Center(
                          child: Semantics(
                            button: true,
                            label: '播放视频',
                            child: GestureDetector(
                              key: const ValueKey<String>('note-video-open'),
                              onTap: () => _openVideo(current),
                              child: Container(
                                width: 66,
                                height: 66,
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(246),
                                  shape: BoxShape.circle,
                                  boxShadow: const <BoxShadow>[
                                    BoxShadow(
                                      color: Color(0x470F143C),
                                      blurRadius: 30,
                                      offset: Offset(0, 14),
                                    ),
                                    BoxShadow(
                                      color: Color(0x29FFFFFF),
                                      spreadRadius: 10,
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: NoteColors.primary,
                                  size: 30,
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 14,
                        bottom: 14,
                        child: Container(
                          height: 27,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0x800C1028),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withAlpha(41),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isVideo
                                    ? Icons.play_arrow_rounded
                                    : Icons.image_outlined,
                                color: Colors.white,
                                size: 13,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isVideo
                                    ? (current.duration != null
                                          ? '视频 ${_formatDuration(current.duration!)}'
                                          : '视频')
                                    : '图片',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (widget.media.length > 1)
                        Positioned(
                          right: 16,
                          bottom: 23,
                          child: Row(
                            children: List<Widget>.generate(
                              widget.media.length,
                              (dot) {
                                final active = dot == _index;
                                return GestureDetector(
                                  key: ValueKey<String>('note-media-dot-$dot'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _jumpTo(dot),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                      vertical: 8,
                                    ),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      width: active ? 22 : 8,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? Colors.white
                                            : Colors.white.withAlpha(115),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.media.length > 1) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.media.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = widget.media[index];
                    final active = index == _index;
                    return GestureDetector(
                      onTap: () {
                        if (item.type == 'video') {
                          _openVideo(item);
                        } else {
                          _jumpTo(index);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 64,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active
                                ? NoteColors.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                          boxShadow: active
                              ? const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x264C5BFF),
                                    blurRadius: 0,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: item.type == 'video'
                            ? DecoratedBox(
                                decoration: const BoxDecoration(
                                  gradient: NoteColors.heroGradient,
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              )
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(
                                    item.url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const ColoredBox(
                                      color: Color(0xFFE5E9FF),
                                      child: Icon(
                                        Icons.image_outlined,
                                        color: Color(0xFF4454E8),
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 3,
                                    bottom: 3,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0x8C131A2D),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        '图 ${index + 1}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  void _openImages(List<RenrenNoteMedia> images, int index) {
    if (images.isEmpty) return;
    Navigator.of(context, rootNavigator: true).push(
      _fadeRoute(
        _FullscreenImagePage(
          images: images,
          initialIndex: index < 0 ? 0 : index,
        ),
      ),
    );
  }

  void _openVideo(RenrenNoteMedia item) {
    final url = item.url;
    if (url.trim().isEmpty) return;
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(_fadeRoute(_NoteVideoViewerPage(url: url, poster: item.poster)));
  }

  static String _formatDuration(double seconds) {
    final value = seconds.isFinite ? seconds.round() : 0;
    final minutes = value ~/ 60;
    final rest = value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${rest.toString().padLeft(2, '0')}';
  }

  Route<T> _fadeRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 210),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _GlassButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;

  const new({required this.tooltip, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(36),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withAlpha(64)),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }
}

class _VideoPoster extends StatelessWidget {
  final VoidCallback onTap;
  final String poster;
  final double? duration;

  const new({required this.onTap, this.poster = '', this.duration});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(gradient: NoteColors.heroGradient),
          ),
          if (poster.trim().isNotEmpty)
            Image.network(
              poster,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0x00000000), Color(0x33000000)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageSlide extends StatelessWidget {
  final String url;
  final VoidCallback onTap;

  const new({required this.url, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey<String>('note-image-$url'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) => const ColoredBox(
          color: NoteColors.mediaBackdrop,
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.white,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }
}

class _FullscreenImagePage extends StatefulWidget {
  final List<RenrenNoteMedia> images;
  final int initialIndex;

  const new({required this.images, required this.initialIndex});

  @override
  State<_FullscreenImagePage> createState() => _FullscreenImagePageState();
}

class _FullscreenImagePageState extends State<_FullscreenImagePage> {
  late final TransformationController _transform;
  late int _index;
  double _zoom = 1;

  @override
  void initState() {
    super.initState();
    _transform = TransformationController();
    _index = widget.initialIndex.clamp(0, widget.images.length - 1);
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _setZoom(double value) {
    final zoom = value.clamp(1.0, 2.5).toDouble();
    _transform.value = Matrix4.diagonal3Values(zoom, zoom, 1);
    setState(() => _zoom = zoom);
  }

  void _onInteraction() {
    final zoom = _transform.value.getMaxScaleOnAxis().clamp(1.0, 2.5);
    if ((zoom - _zoom).abs() > 0.01) setState(() => _zoom = zoom);
  }

  void _switchImage(int delta) {
    final next = (_index + delta).clamp(0, widget.images.length - 1);
    if (next == _index) return;
    _transform.value = Matrix4.identity();
    setState(() {
      _index = next;
      _zoom = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.images[_index];
    final percent = '${(_zoom * 100).round()}%';
    return Scaffold(
      backgroundColor: NoteColors.mediaBackdrop,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  _ViewerButton(
                    icon: Icons.close_rounded,
                    tooltip: '关闭',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '图片查看',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_index + 1} / ${widget.images.length}',
                    style: TextStyle(
                      color: Colors.white.withAlpha(166),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(26),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white.withAlpha(41)),
                    ),
                    child: Text.rich(
                      TextSpan(
                        style: TextStyle(
                          color: Colors.white.withAlpha(190),
                          fontSize: 11,
                        ),
                        children: [
                          const TextSpan(text: '缩放 '),
                          TextSpan(
                            text: percent,
                            style: const TextStyle(
                              color: Color(0xFFFFB56B),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity < -200) _switchImage(1);
                    if (velocity > 200) _switchImage(-1);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: InteractiveViewer(
                      transformationController: _transform,
                      minScale: 1,
                      maxScale: 2.5,
                      onInteractionUpdate: (_) => _onInteraction(),
                      child: ColoredBox(
                        color: const Color(0xFF1B2140),
                        child: SizedBox.expand(
                          child: Image.network(
                            current.url,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    color: Colors.white,
                                    size: 56,
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ZoomButton(
                  onTap: _zoom <= 1 ? null : () => _setZoom(_zoom - 0.25),
                  child: const Text('−'),
                ),
                const SizedBox(width: 12),
                _ZoomButton(
                  wide: true,
                  onTap: () => _setZoom(1),
                  child: Text(percent),
                ),
                const SizedBox(width: 12),
                _ZoomButton(
                  onTap: _zoom >= 2.5 ? null : () => _setZoom(_zoom + 0.25),
                  child: const Text('+'),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: Text(
                '双指缩放或点击下方按钮查看细节',
                style: TextStyle(
                  color: Colors.white.withAlpha(140),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewerButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const new({required this.icon, required this.tooltip, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withAlpha(26),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withAlpha(41)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool wide;

  const new({required this.child, this.onTap, this.wide = false});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: Material(
        color: Colors.white.withAlpha(26),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.white.withAlpha(46)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: wide ? 84 : 42,
            height: 42,
            alignment: Alignment.center,
            child: DefaultTextStyle(
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteVideoViewerPage extends StatefulWidget {
  final String url;
  final String poster;

  const new({required this.url, this.poster = ''});

  @override
  State<_NoteVideoViewerPage> createState() => _NoteVideoViewerPageState();
}

class _NoteVideoViewerPageState extends State<_NoteVideoViewerPage> {
  bool _immersive = false;

  @override
  void dispose() {
    if (_immersive) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void _toggleImmersive() {
    setState(() => _immersive = !_immersive);
    SystemChrome.setEnabledSystemUIMode(
      _immersive ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080A16),
      body: SafeArea(
        top: !_immersive,
        bottom: !_immersive,
        child: Column(
          children: [
            if (!_immersive)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    _ViewerButton(
                      icon: Icons.close_rounded,
                      tooltip: '关闭视频',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        '视频查看',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    _ViewerButton(
                      icon: Icons.open_in_full_rounded,
                      tooltip: '全屏',
                      onTap: _toggleImmersive,
                    ),
                  ],
                ),
              ),
            Expanded(
              child: NoteVideoSlide(
                url: widget.url,
                isFullscreen: _immersive,
                onToggleFullscreen: _toggleImmersive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
