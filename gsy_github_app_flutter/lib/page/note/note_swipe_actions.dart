import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

/// Left-swipe action tray for one note card.
///
/// The foreground only follows horizontal drag. Opening one tray asks the
/// parent to close any sibling; deleting collapses the row after the callback
/// confirms the server operation succeeded.
class NoteSwipeActionTile extends StatefulWidget {
  final bool open;
  final bool showEdit;
  final Widget child;
  final VoidCallback onOpenRequested;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final Future<bool> Function() onDelete;
  final VoidCallback onDeleted;

  const new({
    super.key,
    required this.open,
    required this.showEdit,
    required this.child,
    required this.onOpenRequested,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onDeleted,
  });

  @override
  State<NoteSwipeActionTile> createState() => _NoteSwipeActionTileState();
}

class _NoteSwipeActionTileState extends State<NoteSwipeActionTile>
    with TickerProviderStateMixin {
  static const double _actionWidth = 70;
  static const double _openThreshold = 0.46;
  static const double _actionRevealStart = 0.18;

  late final AnimationController _swipeController;
  late final AnimationController _removeController;
  bool _deleting = false;
  bool _pressed = false;
  bool _dragStartedOpen = false;

  double get _actionExtent => (widget.showEdit ? 2 : 1) * _actionWidth;
  bool get _busy => _deleting;

  @override
  void initState() {
    super.initState();
    _swipeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _removeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 210),
    );
  }

  @override
  void didUpdateWidget(covariant NoteSwipeActionTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open && !widget.open && !_busy) {
      unawaited(_close());
    }
    if (oldWidget.showEdit != widget.showEdit && !_busy) {
      unawaited(_close());
    }
  }

  @override
  void dispose() {
    _swipeController.dispose();
    _removeController.dispose();
    super.dispose();
  }

  Future<void> _open() {
    return _swipeController.animateTo(
      1,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _close() {
    return _swipeController.animateTo(
      0,
      duration: const Duration(milliseconds: 190),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleDragStart(DragStartDetails details) {
    if (_busy) return;
    _dragStartedOpen = _swipeController.value > 0.01;
    if (_pressed) setState(() => _pressed = false);
    if (!_dragStartedOpen) {
      widget.onOpenRequested();
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (_busy) return;
    final delta = details.primaryDelta ?? 0;
    _swipeController.value = (_swipeController.value - delta / _actionExtent)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_busy) return;
    final velocity = details.primaryVelocity ?? 0;
    if (_dragStartedOpen) {
      // 托盘已展开时，轻微右滑或直接松手都立即收起，不再复用打开阈值。
      if (velocity < -160) {
        unawaited(_open());
      } else {
        unawaited(_close());
      }
      _dragStartedOpen = false;
      return;
    }
    // 不响应短距离快速甩动，必须实际向左滑出足够距离才展开，避免误触。
    if (_swipeController.value >= _openThreshold) {
      unawaited(_open());
    } else {
      unawaited(_close());
    }
  }

  void _handleDragCancel() {
    _dragStartedOpen = false;
  }

  void _handleTap() {
    if (_busy) return;
    if (_swipeController.value > 0.01) {
      unawaited(_close());
      return;
    }
    widget.onTap();
  }

  Future<void> _handleEdit() async {
    if (_busy) return;
    await _close();
    if (mounted) widget.onEdit();
  }

  Future<void> _handleDelete() async {
    if (_busy) return;
    setState(() => _deleting = true);

    var shouldRemove = false;
    try {
      shouldRemove = await widget.onDelete();
    } catch (_) {
      shouldRemove = false;
    }
    if (!mounted) return;
    if (!shouldRemove) {
      setState(() => _deleting = false);
      await _close();
      return;
    }

    await _removeController.forward(from: 0);
    if (mounted) widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return SizeTransition(
      sizeFactor: ReverseAnimation(_removeController),
      alignment: Alignment.topCenter,
      child: FadeTransition(
        opacity: ReverseAnimation(_removeController),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: _handleDragStart,
          onHorizontalDragUpdate: _handleDragUpdate,
          onHorizontalDragEnd: _handleDragEnd,
          onHorizontalDragCancel: _handleDragCancel,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(NoteMetrics.cardRadius),
                    child: ColoredBox(
                      color: palette.surface,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: _actionExtent,
                          child: AnimatedBuilder(
                            animation: _swipeController,
                            builder: (context, child) {
                              final value = _swipeController.value;
                              final editProgress = const Interval(
                                0,
                                0.66,
                                curve: Curves.easeOutCubic,
                              ).transform(value);
                              final deleteProgress = Interval(
                                widget.showEdit ? 0.34 : 0,
                                1,
                                curve: Curves.easeOutCubic,
                              ).transform(value);
                              return Row(
                                children: [
                                  if (widget.showEdit)
                                    _buildAction(
                                      label: '编辑',
                                      icon: Icons.edit_outlined,
                                      background: palette.primarySoft,
                                      foreground: palette.primary,
                                      progress: editProgress,
                                      onTap: _handleEdit,
                                    ),
                                  _buildAction(
                                    label: '删除',
                                    icon: Icons.delete_outline_rounded,
                                    background: const Color(0xFFFFE8E8),
                                    foreground: palette.danger,
                                    progress: deleteProgress,
                                    onTap: _handleDelete,
                                    busy: _deleting,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _swipeController,
                  child: widget.child,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
                        -_swipeController.value * _actionExtent,
                        0,
                      ),
                      child: AnimatedScale(
                        scale: _pressed ? 0.985 : 1,
                        duration: const Duration(milliseconds: 110),
                        curve: Curves.easeOut,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: _busy
                              ? null
                              : (_) => setState(() => _pressed = true),
                          onTapUp: _busy
                              ? null
                              : (_) => setState(() => _pressed = false),
                          onTapCancel: _busy
                              ? null
                              : () => setState(() => _pressed = false),
                          onTap: _busy ? null : _handleTap,
                          child: child,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAction({
    required String label,
    required IconData icon,
    required Color background,
    required Color foreground,
    required double progress,
    required VoidCallback onTap,
    bool busy = false,
  }) {
    final visibleProgress =
        ((progress - _actionRevealStart) / (1 - _actionRevealStart))
            .clamp(0.0, 1.0)
            .toDouble();
    final curved = Curves.easeOutCubic.transform(visibleProgress);
    return Opacity(
      opacity: curved,
      child: Transform.translate(
        offset: Offset((1 - curved) * 14, 0),
        child: SizedBox(
          width: _actionWidth,
          child: Material(
            color: background,
            child: InkWell(
              onTap: !busy && curved >= 0.85 ? onTap : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: NoteColors.danger,
                      ),
                    )
                  else
                    Icon(icon, color: foreground, size: 18),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
