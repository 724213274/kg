import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
  static const List<String> _iconAssets = <String>[
    'static/icons/tabbar/d-journal-note-inactive.svg',
    'static/icons/tabbar/d-journal-note-active.svg',
    'static/icons/tabbar/d-journal-my-inactive.svg',
    'static/icons/tabbar/d-journal-my-active.svg',
  ];

  Timer? _doubleTapResetTimer;
  int? _lastTapIndex;
  bool _iconsPreloaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iconsPreloaded) return;
    _iconsPreloaded = true;
    for (final asset in _iconAssets) {
      SvgAssetLoader(asset).loadBytes(context).ignore();
    }
  }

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

    // 单击立即切换；双击识别由轻量计时器完成，不再阻塞第一次点击。
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Material(
      color: palette.surface,
      child: SafeArea(
        top: false,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _NoteBottomBarItem(
                label: '笔记',
                selected: widget.selectedIndex == 0,
                iconAsset: _iconAssets[0],
                selectedIconAsset: _iconAssets[1],
                contentKey: const ValueKey<String>('note-tab-content'),
                onTap: () => _handleTap(0),
              ),
              _NoteBottomBarItem(
                label: '我的',
                selected: widget.selectedIndex == 1,
                iconAsset: _iconAssets[2],
                selectedIconAsset: _iconAssets[3],
                contentKey: const ValueKey<String>('my-tab-content'),
                onTap: () => _handleTap(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteBottomBarItem extends StatelessWidget {
  final String label;
  final bool selected;
  final String iconAsset;
  final String selectedIconAsset;
  final Key? contentKey;
  final VoidCallback onTap;

  const new({
    required this.label,
    required this.selected,
    required this.iconAsset,
    required this.selectedIconAsset,
    this.contentKey,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final color = selected ? palette.text : palette.subtext;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (selected)
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(width: 24, height: 2, color: palette.text),
                ),
              Center(
                child: Column(
                  key: contentKey,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      selected ? selectedIconAsset : iconAsset,
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                      // 未选中态是单色线框，跟随主题 subtext，深色模式也清晰；
                      // 选中态保留手账方案的象牙纸页、鼠尾草与珊瑚色。
                      colorFilter: selected
                          ? null
                          : ColorFilter.mode(color, BlendMode.srcIn),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
