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
      color: palette.header,
      padding: EdgeInsets.only(
        top: topInset,
        left: onBack == null ? 16 : 4,
        right: 8,
      ),
      child: Row(
        children: [
          if (onBack != null)
            SizedBox(
              width: 44,
              height: 44,
              child: IconButton(
                tooltip: '返回',
                onPressed: onBack,
                padding: EdgeInsets.zero,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: NoteColors.porcelain,
                  size: 32,
                ),
              ),
            ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NoteTextStyles.chromeTitle,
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

  const new({super.key, required this.total, required this.activeDays});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final today = DateTime.now().weekday;
    const labels = <String>['一', '二', '三', '四', '五', '六', '日'];
    final active = <int>{
      for (var index = 0; index < activeDays.clamp(0, 7); index += 1)
        (today - index - 1) % 7 + 1,
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(
        NoteMetrics.pagePadding,
        16,
        NoteMetrics.pagePadding,
        0,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(NoteMetrics.cardRadius),
        boxShadow: NoteMetrics.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '本周已学 ${activeDays.clamp(0, 7)} 天',
                style: TextStyle(
                  color: palette.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              Text(
                '累计 $total 篇',
                style: NoteTextStyles.sectionLabel.copyWith(
                  color: palette.subtext,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: palette.border),
          const SizedBox(height: 12),
          Row(
            children: List<Widget>.generate(7, (index) {
              final day = index + 1;
              final isToday = day == today;
              final isActive = active.contains(day) || isToday;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 2,
                      height: isActive ? 20 : 8,
                      decoration: BoxDecoration(
                        color: isToday
                            ? palette.coral
                            : isActive
                            ? palette.text
                            : palette.border,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      labels[index],
                      style: NoteTextStyles.meta.copyWith(
                        color: isToday ? palette.text : palette.subtext,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              );
            }),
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
    NoteFilterOption('全部状态', ''),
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
      padding: const EdgeInsets.symmetric(horizontal: NoteMetrics.pagePadding),
      child: Column(
        children: [
          _NoteFilterRow(
            options: subjectOptions,
            selected: subject,
            onChanged: onSubjectChanged,
          ),
          Container(height: 1, color: palette.border),
          _NoteFilterRow(
            options: statusOptions,
            selected: status,
            onChanged: onStatusChanged,
          ),
        ],
      ),
    );
  }
}

class _NoteFilterRow extends StatelessWidget {
  final List<NoteFilterOption> options;
  final String selected;
  final ValueChanged<String> onChanged;

  const new({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final option = options[index];
          final active = option.value == selected;
          return Semantics(
            selected: active,
            button: true,
            child: InkWell(
              onTap: () => onChanged(option.value),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              focusColor: Colors.transparent,
              overlayColor: const WidgetStatePropertyAll<Color>(
                Colors.transparent,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    option.label,
                    style: TextStyle(
                      color: active ? palette.text : palette.subtext,
                      fontSize: 15,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  if (active)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(height: 2, color: palette.text),
                    ),
                ],
              ),
            ),
          );
        },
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
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        border: Border.all(color: palette.text),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          subject,
          style: TextStyle(
            color: palette.text,
            fontSize: 12,
            height: 1,
            leadingDistribution: TextLeadingDistribution.even,
            fontWeight: subject == '申论' ? FontWeight.w700 : FontWeight.w500,
          ),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: published ? palette.olive : Colors.transparent,
            border: published ? null : Border.all(color: palette.subtext),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          status,
          style: NoteTextStyles.meta.copyWith(
            color: published ? palette.olive : palette.subtext,
            fontWeight: published ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class NoteRuledPreview extends StatelessWidget {
  final String content;

  const new({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final lines = _previewLines(content);
    return SizedBox(
      height: 176,
      width: double.infinity,
      child: CustomPaint(
        painter: _RuledPaperPainter(palette),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(52, 13, 16, 12),
          child: Text(
            lines.join('\n'),
            maxLines: 5,
            overflow: TextOverflow.clip,
            style: TextStyle(
              color: palette.inkHand,
              fontSize: 13,
              height: 24 / 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  List<String> _previewLines(String value) {
    final normalized = value
        .replaceAll(RegExp(r'[\r\n]+'), '\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .trim();
    if (normalized.isEmpty) {
      return const <String>[
        '一、总：记录今天最重要的学习判断',
        '二、分：写下关键步骤和判断依据',
        '三、易错：标记仍然容易混淆的地方',
        '四、复盘：把下一次要练习的动作写清楚',
      ];
    }
    final pieces = normalized
        .split(RegExp(r'[。；\n]+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .take(4)
        .toList(growable: false);
    final lines = <String>[
      ...pieces,
      if (pieces.length < 2) '二、分：梳理结构与关键步骤',
      if (pieces.length < 3) '三、复盘：标出易错点和遗漏条件',
      if (pieces.length < 4) '四、总：用一句话收束今天的收获',
    ];
    const prefixes = <String>['一、总：', '二、分：', '三、分：', '四、总：'];
    return List<String>.generate(
      lines.length,
      (index) => RegExp(r'^[一二三四]、').hasMatch(lines[index])
          ? lines[index]
          : '${prefixes[index]}${lines[index]}',
    );
  }
}

class _RuledPaperPainter extends CustomPainter {
  final NoteThemeData palette;

  const new(this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.ruledPaper);
    final linePaint = Paint()
      ..color = palette.ruledLine
      ..strokeWidth = 1;
    for (double y = 23; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    canvas.drawLine(
      const Offset(40, 0),
      Offset(40, size.height),
      Paint()
        ..color = palette.coral.withAlpha(150)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _RuledPaperPainter oldDelegate) =>
      oldDelegate.palette != palette;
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
        padding: const EdgeInsets.fromLTRB(32, 80, 32, 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: palette.border),
                shape: BoxShape.circle,
              ),
              child: Text(
                '记',
                style: TextStyle(
                  color: palette.text,
                  fontFamily: NoteTextStyles.serifFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: palette.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: NoteTextStyles.summary.copyWith(
                color: palette.subtext,
                fontSize: 14,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.text,
                  side: BorderSide(color: palette.text),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      NoteMetrics.controlRadius,
                    ),
                  ),
                ),
                child: Text(retryLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
