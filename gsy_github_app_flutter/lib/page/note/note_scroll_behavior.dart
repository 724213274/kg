import 'dart:async';

import 'package:flutter/material.dart';

/// Keeps edge overscroll available to [RefreshIndicator] without applying the
/// Android glow or stretch transform to a short note list.
class NoteScrollBehavior extends MaterialScrollBehavior {
  const new();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

/// Note list scroll surface.
///
/// When [lockScroll] is true, the list never moves and a vertical pull invokes
/// the same [RefreshIndicator] programmatically. This keeps short note lists
/// completely fixed while preserving pull-to-refresh.
class NoteRefreshSurface extends StatefulWidget {
  final bool lockScroll;
  final ScrollController controller;
  final Future<void> Function() onRefresh;
  final Color? color;
  final Color? backgroundColor;
  final bool Function(ScrollNotification notification)? onNotification;
  final List<Widget> slivers;

  const new({
    super.key,
    required this.lockScroll,
    required this.controller,
    required this.onRefresh,
    required this.slivers,
    this.color,
    this.backgroundColor,
    this.onNotification,
  });

  @override
  State<NoteRefreshSurface> createState() => _NoteRefreshSurfaceState();
}

class _NoteRefreshSurfaceState extends State<NoteRefreshSurface> {
  static const double _pullThreshold = 72;

  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();
  Offset? _pointerStart;
  double _pullDistance = 0;
  bool _refreshTriggered = false;

  @override
  void didUpdateWidget(covariant NoteRefreshSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lockScroll != widget.lockScroll) {
      _resetPull();
    }
  }

  void _resetPull() {
    _pointerStart = null;
    _pullDistance = 0;
    _refreshTriggered = false;
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!widget.lockScroll) return;
    _pointerStart = event.position;
    _pullDistance = 0;
    _refreshTriggered = false;
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final start = _pointerStart;
    if (!widget.lockScroll || start == null) return;
    final delta = event.position - start;
    if (delta.dy <= 0 || delta.dy <= delta.dx.abs()) return;
    if (delta.dy > _pullDistance) _pullDistance = delta.dy;

    if (_pullDistance >= _pullThreshold && !_refreshTriggered) {
      _refreshTriggered = true;
      final refresh = _refreshKey.currentState?.show();
      if (refresh != null) unawaited(refresh);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget scrollView = NotificationListener<ScrollNotification>(
      onNotification: widget.onNotification ?? (_) => false,
      child: CustomScrollView(
        controller: widget.controller,
        physics: widget.lockScroll
            ? const NeverScrollableScrollPhysics()
            : const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
        slivers: widget.slivers,
      ),
    );

    if (widget.lockScroll) {
      scrollView = Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _handlePointerDown,
        onPointerMove: _handlePointerMove,
        onPointerUp: (_) => _resetPull(),
        onPointerCancel: (_) => _resetPull(),
        child: scrollView,
      );
    }

    return RefreshIndicator(
      key: _refreshKey,
      color: widget.color ?? Theme.of(context).colorScheme.secondary,
      backgroundColor: widget.backgroundColor,
      onRefresh: widget.onRefresh,
      child: ScrollConfiguration(
        behavior: const NoteScrollBehavior(),
        child: scrollView,
      ),
    );
  }
}
