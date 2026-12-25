import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

class NoteFilterOption {
  final String label;
  final String value;

  const new(this.label, this.value);
}

class NoteChromeBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  const new({super.key, required this.title, this.onBack, this.trailing});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      height: NoteMetrics.headerHeight + topInset,
      color: palette.background,
      padding: EdgeInsets.only(top: topInset, left: 8, right: 12),
      child: Row(
        children: [
          if (onBack != null)
            SizedBox(
              width: 42,
              height: 42,
              child: IconButton(
                tooltip: '返回',
                onPressed: onBack,
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: palette.text,
                  size: 19,
                ),
              ),
            ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.text,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.1,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class NoteWeeklySummary extends StatelessWidget {
  final int total;
  final int activeDays;
  final VoidCallback? onSearch;

  const new({
    super.key,
    required this.total,
    required this.activeDays,
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final today = DateTime.now().weekday;
    final days = activeDays.clamp(0, 7);
    const labels = <String>['一', '二', '三', '四', '五', '六', '日'];
    final active = <int>{
      for (var index = 0; index < days; index += 1) (today - index - 1) % 7 + 1,
      today,
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      decoration: BoxDecoration(
        gradient: NoteColors.heroGradient,
        borderRadius: BorderRadius.circular(NoteMetrics.heroRadius),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x474C5BFF),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -82,
            child: Container(
              width: 210,
              height: 210,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[Color(0x38FFFFFF), Color(0x00FFFFFF)],
                  stops: <double>[0, 0.68],
                ),
              ),
            ),
          ),
          Positioned(
            left: -52,
            bottom: -76,
            child: Container(
              width: 150,
              height: 150,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[Color(0x26FFFFFF), Color(0x00FFFFFF)],
                  stops: <double>[0, 0.7],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(41),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withAlpha(56),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white,
                                  size: 12,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  '进步笔记',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.8,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 9),
                          const Text(
                            '今天也要进步一点点',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              height: 1.3,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '已连续学习 $days 天 · 累计 $total 篇',
                            style: TextStyle(
                              color: Colors.white.withAlpha(210),
                              fontSize: 11.4,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: '搜索笔记',
                      child: InkWell(
                        key: const ValueKey<String>('note-hero-search'),
                        onTap: onSearch,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(41),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withAlpha(64),
                            ),
                          ),
                          child: const Icon(
                            Icons.search_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(9, 7, 9, 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(33),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withAlpha(51)),
                  ),
                  child: Row(
                    children: [
                      Text.rich(
                        TextSpan(
                          style: TextStyle(
                            color: Colors.white.withAlpha(245),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                          children: [
                            const TextSpan(text: '本周已学 '),
                            TextSpan(
                              text: '$days',
                              style: const TextStyle(fontSize: 12),
                            ),
                            const TextSpan(text: ' 天'),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ...List<Widget>.generate(7, (index) {
                        final day = index + 1;
                        final isToday = day == today;
                        final isActive = active.contains(day);
                        return Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 21,
                                height: 21,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isToday
                                      ? null
                                      : isActive
                                      ? Colors.white.withAlpha(242)
                                      : Colors.transparent,
                                  gradient: isToday
                                      ? NoteColors.warmGradient
                                      : null,
                                  border: isActive || isToday
                                      ? null
                                      : Border.all(
                                          color: Colors.white.withAlpha(86),
                                        ),
                                  boxShadow: isToday
                                      ? const <BoxShadow>[
                                          BoxShadow(
                                            color: Color(0x59FF6A56),
                                            blurRadius: 12,
                                            offset: Offset(0, 5),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: isActive || isToday
                                    ? Icon(
                                        Icons.check_rounded,
                                        size: 12,
                                        color: isToday
                                            ? Colors.white
                                            : palette.primary,
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                labels[index],
                                style: TextStyle(
                                  color: isToday
                                      ? Colors.white
                                      : Colors.white.withAlpha(175),
                                  fontSize: 9,
                                  fontWeight: isToday
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NoteFilterStack extends StatelessWidget {
  final String subject;
  final String status;
  final ValueChanged<String> onSubjectChanged;
  final ValueChanged<String> onStatusChanged;

  static const List<NoteFilterOption> subjectOptions = <NoteFilterOption>[
    NoteFilterOption('全部科目', ''),
    NoteFilterOption('行测', '行测'),
    NoteFilterOption('申论', '申论'),
  ];

  static const List<NoteFilterOption> statusOptions = <NoteFilterOption>[
    NoteFilterOption('全部', ''),
    NoteFilterOption('已发布', '已发布'),
    NoteFilterOption('草稿', '草稿'),
  ];

  const new({
    super.key,
    required this.subject,
    required this.status,
    required this.onSubjectChanged,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Container(
      color: palette.background,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      for (final option in subjectOptions) ...[
                        _SubjectPill(
                          option: option,
                          active: option.value == subject,
                          onTap: () => onSubjectChanged(option.value),
                        ),
                        if (option != subjectOptions.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0xFFE5E9F3)),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: 17,
                  color: palette.subtext,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 38,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: palette.brightnessSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                for (final option in statusOptions)
                  Expanded(
                    child: _StatusSegment(
                      label: option.label,
                      active: option.value == status,
                      onTap: () => onStatusChanged(option.value),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension on NoteThemeData {
  Color get brightnessSoft =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? const Color(0xFF202541)
      : const Color(0xFFE9ECF6);
}

class _SubjectPill extends StatelessWidget {
  final NoteFilterOption option;
  final bool active;
  final VoidCallback onTap;

  const new({required this.option, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final dotColor = option.value == '行测'
        ? palette.primary
        : option.value == '申论'
        ? palette.accent
        : null;
    return Semantics(
      selected: active,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: active ? palette.text : palette.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? palette.text : const Color(0xFFE5E9F3),
            ),
            boxShadow: active
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x2E131A2D),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? Colors.white : dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                option.label,
                style: TextStyle(
                  color: active ? Colors.white : palette.subtext,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusSegment extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const new({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 190),
        curve: Curves.easeOut,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? palette.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x17273859),
                    blurRadius: 7,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? palette.text : const Color(0xFF7A839E),
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class NoteSubjectBadge extends StatelessWidget {
  final String subject;

  const new({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final shenlun = subject == '申论';
    final bg = shenlun ? palette.accentSoft : palette.primarySoft;
    final fg = shenlun ? const Color(0xFFCE5F22) : const Color(0xFF4250E8);
    return Container(
      height: 23,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        subject,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          height: 1,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class NoteStatusLabel extends StatelessWidget {
  final String status;

  const new({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final published = status == '已发布';
    final color = published ? palette.green : palette.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: published ? color : Colors.transparent,
            border: published ? null : Border.all(color: color, width: 1.3),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          status,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: published ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class NoteEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  const new({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.retryLabel = '重试',
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 64, 32, 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: palette.primary,
                size: 25,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                color: palette.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.subtext,
                fontSize: 13.5,
                height: 1.7,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              GestureDetector(
                onTap: onRetry,
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: NoteColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x404C5BFF),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Text(
                    retryLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
