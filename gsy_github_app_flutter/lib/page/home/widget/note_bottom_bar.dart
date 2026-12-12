import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

class NoteBottomBar extends StatelessWidget {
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
            children: [
              _NoteBottomBarItem(
                label: '笔记',
                selected: selectedIndex == 0,
                icon: Icons.menu_book_outlined,
                selectedIcon: Icons.menu_book_rounded,
                onTap: () => onTap(0),
                onDoubleTap: () => onDoubleTap(0),
              ),
              _NoteBottomBarItem(
                label: '我的',
                selected: selectedIndex == 1,
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                onTap: () => onTap(1),
                onDoubleTap: () => onDoubleTap(1),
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
  final IconData icon;
  final IconData selectedIcon;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;

  const new({
    required this.label,
    required this.selected,
    required this.icon,
    required this.selectedIcon,
    required this.onTap,
    required this.onDoubleTap,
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
          onDoubleTap: onDoubleTap,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              if (selected)
                Container(width: 24, height: 2, color: palette.text),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(selected ? selectedIcon : icon, color: color, size: 24),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
