import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

class ProfileWeekStrip extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;
    const labels = <String>['一', '二', '三', '四', '五', '六', '日'];
    const activeDays = <int>{1, 2, 4, 5, 7};
    return Row(
      children: List<Widget>.generate(7, (index) {
        final day = index + 1;
        final active = activeDays.contains(day);
        final current = day == today;
        return Expanded(
          child: Column(
            children: [
              Container(
                width: 2,
                height: active ? 20 : 8,
                decoration: BoxDecoration(
                  color: current
                      ? NoteColors.coral
                      : active
                      ? NoteColors.porcelain
                      : NoteColors.porcelain.withAlpha(74),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                labels[index],
                style: TextStyle(
                  color: NoteColors.porcelain.withAlpha(180),
                  fontSize: 12,
                  fontWeight: current ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class SettingsSection extends StatelessWidget {
  final String label;
  final List<Widget> children;

  const new({super.key, required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: NoteTextStyles.sectionLabel.copyWith(color: palette.subtext),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border.all(color: palette.border),
            borderRadius: BorderRadius.circular(NoteMetrics.cardRadius),
            boxShadow: NoteMetrics.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var index = 0; index < children.length; index += 1) ...[
                children[index],
                if (index != children.length - 1)
                  Container(height: 1, color: palette.border),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool delegateTrailingTap;

  const new({
    super.key,
    required this.label,
    required this.trailing,
    required this.onTap,
    this.subtitle,
    this.onLongPress,
    this.delegateTrailingTap = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      splashColor: Colors.transparent,
      highlightColor: palette.subtext.withAlpha(16),
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, subtitle == null ? 0 : 10, 12, 0),
          child: _content(palette),
        ),
      ),
    );
  }

  Widget _content(NoteThemeData palette) {
    if (subtitle == null) {
      return SizedBox(
        height: 50,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: palette.text, fontSize: 16),
              ),
            ),
            IgnorePointer(ignoring: delegateTrailingTap, child: trailing),
          ],
        ),
      );
    }
    return SizedBox(
      height: 58,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: palette.text, fontSize: 16),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NoteTextStyles.meta.copyWith(
                    color: palette.subtext,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IgnorePointer(ignoring: delegateTrailingTap, child: trailing),
        ],
      ),
    );
  }
}

class ValueChevron extends StatelessWidget {
  final String value;

  const new({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: NoteTextStyles.summary.copyWith(
            color: palette.subtext,
            fontSize: 15,
          ),
        ),
        const SizedBox(width: 4),
        Icon(Icons.chevron_right_rounded, color: palette.subtext, size: 22),
      ],
    );
  }
}

class NotePreferenceSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const new({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return SizedBox(
      width: 44,
      height: 24,
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: value ? palette.header : palette.border,
              border: Border.all(
                color: value ? palette.header : palette.border,
              ),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            left: value ? 22 : 2,
            top: 2,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: value ? const Color(0xFFF4F7F8) : palette.surface,
                border: value ? null : Border.all(color: palette.border),
                shape: BoxShape.circle,
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x1A1E2B27),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
