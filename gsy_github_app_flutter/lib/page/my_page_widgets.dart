import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

class ProfileWeekStrip extends StatelessWidget {
  final List<bool>? checkins;

  const new({super.key, this.checkins});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;
    const labels = <String>['一', '二', '三', '四', '五', '六', '日'];
    const activeDays = <int>{1, 2, 4, 5};
    return Row(
      children: List<Widget>.generate(7, (index) {
        final day = index + 1;
        final active = checkins != null && index < checkins!.length
            ? checkins![index]
            : (activeDays.contains(day) || day == today);
        final current = day == today;
        return Expanded(
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current
                      ? null
                      : active
                      ? Colors.white.withAlpha(242)
                      : Colors.transparent,
                  gradient: current ? NoteColors.warmGradient : null,
                  border: active || current
                      ? null
                      : Border.all(color: Colors.white.withAlpha(86)),
                  boxShadow: current
                      ? const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x4DFF6A56),
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: active
                    ? Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: current ? Colors.white : NoteColors.primary,
                      )
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                labels[index],
                style: TextStyle(
                  color: Colors.white.withAlpha(current ? 255 : 180),
                  fontSize: 10,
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
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: NoteTextStyles.sectionLabel.copyWith(
              color: palette.textMuted,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: NoteMetrics.softShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var index = 0; index < children.length; index += 1) ...[
                children[index],
                if (index != children.length - 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 55, right: 13),
                    child: Container(
                      height: 1,
                      color: palette.border.withAlpha(210),
                    ),
                  ),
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
  final IconData? icon;
  final Color? iconBackground;
  final Color? iconColor;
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
    this.icon,
    this.iconBackground,
    this.iconColor,
    this.onLongPress,
    this.delegateTrailingTap = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        splashColor: Colors.transparent,
        highlightColor: palette.primary.withAlpha(10),
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: subtitle == null ? 49 : 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: iconBackground ?? palette.primarySoft,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      icon,
                      size: 16,
                      color: iconColor ?? palette.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: subtitle == null
                      ? Text(
                          label,
                          style: TextStyle(
                            color: palette.text,
                            fontSize: 13.8,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                color: palette.text,
                                fontSize: 13.8,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.textMuted,
                                fontSize: 10.6,
                              ),
                            ),
                          ],
                        ),
                ),
                IgnorePointer(ignoring: delegateTrailingTap, child: trailing),
              ],
            ),
          ),
        ),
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
          style: TextStyle(
            color: palette.textMuted,
            fontSize: 12.3,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 3),
        const Icon(
          Icons.chevron_right_rounded,
          color: Color(0xFFB3B9CB),
          size: 16,
        ),
      ],
    );
  }
}

class FavoritesEntryCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const new({super.key, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey<String>('my-favorites-entry'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        splashColor: Colors.transparent,
        highlightColor: palette.primary.withAlpha(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color.alphaBlend(palette.accentSoft.withAlpha(210), palette.surface),
                Color.alphaBlend(palette.primarySoft.withAlpha(190), palette.surface),
              ],
            ),
            borderRadius: BorderRadius.circular(19),
            boxShadow: NoteMetrics.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: NoteColors.warmGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: NoteMetrics.floatingShadow,
                ),
                child: const Icon(
                  Icons.bookmark_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '我的收藏',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 13.4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      count > 0 ? '$count 篇收藏 · 随时回来复习' : '把重点内容留在手边',
                      style: TextStyle(
                        color: palette.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 25,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.accent.withAlpha(42)),
                ),
                child: Text(
                  '$count 篇',
                  style: const TextStyle(
                    color: Color(0xFFCE5F22),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: palette.textMuted,
                size: 17,
              ),
            ],
          ),
        ),
      ),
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
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 46,
        height: 27,
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: value ? null : const Color(0xFFDCE1EE),
                gradient: value ? NoteColors.primaryGradient : null,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              left: value ? 21.5 : 2.5,
              top: 2.5,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x38273859),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                  border: value
                      ? null
                      : Border.all(color: palette.border.withAlpha(180)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
