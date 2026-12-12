import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class NoteVideoSlide extends StatefulWidget {
  final String url;

  const new({super.key, required this.url});

  @override
  State<NoteVideoSlide> createState() => _NoteVideoSlideState();
}

class _NoteVideoSlideState extends State<NoteVideoSlide> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = controller;
    _initialize(controller);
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
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _openFullscreen() async {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      await controller.pause();
      if (mounted) setState(() {});
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _FullscreenVideoPage(url: widget.url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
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

    final controller = _controller!;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openFullscreen,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: controller.value.isInitialized
                  ? controller.value.size.width
                  : 16,
              height: controller.value.isInitialized
                  ? controller.value.size.height
                  : 9,
              child: VideoPlayer(controller),
            ),
          ),
          if (!controller.value.isInitialized)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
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
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = controller;
    _initialize(controller);
  }

  Future<void> _initialize(VideoPlayerController controller) async {
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      if (mounted) setState(() {});
    } catch (_) {
      await controller.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null) return;
    setState(() {
      controller.value.isPlaying ? controller.pause() : controller.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_failed)
              const Center(
                child: Icon(
                  Icons.videocam_off_outlined,
                  color: Colors.white,
                  size: 56,
                ),
              )
            else
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _togglePlayback,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: controller.value.isInitialized
                        ? controller.value.aspectRatio
                        : 16 / 9,
                    child: VideoPlayer(controller),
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
