import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note_api.dart';
import 'note_video_slide.dart';

class NoteMediaCarousel extends StatefulWidget {
  final List<RenrenNoteMedia> media;

  const new({super.key, required this.media});

  @override
  State<NoteMediaCarousel> createState() => _NoteMediaCarouselState();
}

class _NoteMediaCarouselState extends State<NoteMediaCarousel> {
  late final PageController _controller;
  final ValueNotifier<int> _index = ValueNotifier<int>(0);
  double _dragDistance = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _index.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    if (widget.media.isEmpty) {
      return AspectRatio(
        aspectRatio: 8 / 5,
        child: ColoredBox(
          color: palette.surface,
          child: const Center(
            child: Icon(Icons.photo_library_outlined, size: 64),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final mediaHeight = constraints.maxWidth / (8 / 5);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: mediaHeight,
              width: constraints.maxWidth,
              child: ColoredBox(
                color: palette.mediaBackdrop,
                child: PageView.builder(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: widget.media.length,
                  onPageChanged: (value) => _index.value = value,
                  itemBuilder: (context, index) {
                    final item = widget.media[index];
                    final content = item.type == 'video'
                        ? NoteVideoSlide(url: item.url)
                        : _ImageSlide(url: item.url);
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
              ),
            ),
            SizedBox(
              height: 36,
              child: ColoredBox(
                color: palette.surface,
                child: widget.media.length <= 1
                    ? const SizedBox.shrink()
                    : ValueListenableBuilder<int>(
                        valueListenable: _index,
                        builder: (context, index, child) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(widget.media.length, (dot) {
                              final active = dot == index;
                              return GestureDetector(
                                key: ValueKey<String>('note-media-dot-$dot'),
                                onTap: () => _controller.animateToPage(
                                  dot,
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOut,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 12,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: active ? 20 : 12,
                                    height: 2,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? palette.text
                                          : palette.border,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _finishHorizontalDrag(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final distance = _dragDistance.abs() > 20
        ? _dragDistance
        : velocity.abs() > 80
        ? -velocity
        : 0.0;
    _dragDistance = 0;
    if (distance.abs() < 20) return;

    final direction = distance < 0 ? 1 : -1;
    final next = (_index.value + direction).clamp(0, widget.media.length - 1);
    if (next == _index.value) return;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }
}

class _ImageSlide extends StatelessWidget {
  final String url;

  const new({required this.url});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey<String>('note-image-$url'),
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (context) => _FullscreenImagePage(url: url),
        ),
      ),
      child: Image.network(
        url,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) => const ColoredBox(
          color: Colors.black,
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

class _FullscreenImagePage extends StatelessWidget {
  final String url;

  const new({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white,
                    size: 56,
                  ),
                ),
              ),
            ),
            const Positioned(left: 8, top: 4, child: _FullscreenCloseButton()),
          ],
        ),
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
