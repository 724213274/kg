import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

class NoteBottomBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final ValueChanged<int> onDoubleTap;

  const new({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.onDoubleTap,
  });

  @override
  State<NoteBottomBar> createState() => _NoteBottomBarState();
}

class _NoteBottomBarState extends State<NoteBottomBar> {
  Timer? _doubleTapResetTimer;
  int? _lastTapIndex;

  @override
  void dispose() {
    _doubleTapResetTimer?.cancel();
    super.dispose();
  }

  void _handleTap(int index) {
    if (_lastTapIndex == index) {
      _doubleTapResetTimer?.cancel();
      _doubleTapResetTimer = null;
      _lastTapIndex = null;
      widget.onDoubleTap(index);
      return;
    }

    _doubleTapResetTimer?.cancel();
    _lastTapIndex = index;
    _doubleTapResetTimer = Timer(kDoubleTapTimeout, () {
      _doubleTapResetTimer = null;
      _lastTapIndex = null;
    });

    // 单击立即切换；双击识别由轻量计时器完成，不阻塞第一次点击。
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Container(
            height: 66,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: palette.surface.withAlpha(242),
              borderRadius: BorderRadius.circular(NoteMetrics.dockRadius),
              border: Border.all(color: palette.surface.withAlpha(230)),
              boxShadow: NoteMetrics.dockShadow,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _NoteBottomBarItem(
                  label: '笔记',
                  icon: Icons.description_outlined,
                  selected: widget.selectedIndex == 0,
                  contentKey: const ValueKey<String>('note-tab-content'),
                  onTap: () => _handleTap(0),
                ),
                _NoteBottomBarItem(
                  label: '我的',
                  icon: Icons.person_outline_rounded,
                  selected: widget.selectedIndex == 1,
                  contentKey: const ValueKey<String>('my-tab-content'),
                  onTap: () => _handleTap(1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteBottomBarItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Key? contentKey;
  final VoidCallback onTap;

  const new({
    required this.label,
    required this.icon,
    required this.selected,
    this.contentKey,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final color = selected ? palette.primary : const Color(0xFF8F97B0);
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: selected ? palette.primarySoft : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Column(
                key: contentKey,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: color),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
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
