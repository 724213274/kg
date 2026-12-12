import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note_api.dart';
import 'note_content_utils.dart';
import 'note_design.dart';

class NoteCard extends StatelessWidget {
  final RenrenNote note;
  final String summary;
  final bool featured;

  const new({
    super.key,
    required this.note,
    required this.summary,
    this.featured = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final title = note.title.isEmpty ? '未命名笔记' : note.title;
    final body = plainNoteText(note.content);
    final summaryText = summary.isEmpty
        ? (body.isEmpty ? '暂无内容' : body)
        : summary;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(NoteMetrics.cardRadius),
        boxShadow: NoteMetrics.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: featured
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NoteRuledPreview(content: body.isEmpty ? summaryText : body),
                Container(height: 1, color: palette.border),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildFeaturedBody(palette, title, summaryText),
                ),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: _buildRegularBody(palette, title, summaryText),
            ),
    );
  }

  Widget _buildFeaturedBody(
    NoteThemeData palette,
    String title,
    String summaryText,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labels(),
        const SizedBox(height: 12),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: NoteTextStyles.cardTitle.copyWith(color: palette.text),
        ),
        const SizedBox(height: 4),
        Text(
          summaryText,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: NoteTextStyles.summary.copyWith(color: palette.subtext),
        ),
        const SizedBox(height: 12),
        _meta(palette),
      ],
    );
  }

  Widget _buildRegularBody(
    NoteThemeData palette,
    String title,
    String summaryText,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: NoteTextStyles.cardTitle.copyWith(color: palette.text),
        ),
        const SizedBox(height: 4),
        Text(
          summaryText,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: NoteTextStyles.summary.copyWith(color: palette.subtext),
        ),
        const SizedBox(height: 12),
        _labels(),
        const SizedBox(height: 12),
        _meta(palette),
      ],
    );
  }

  Widget _labels() {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (note.subject.isNotEmpty) NoteSubjectBadge(subject: note.subject),
        if (note.status.isNotEmpty) NoteStatusLabel(status: note.status),
      ],
    );
  }

  Widget _meta(NoteThemeData palette) {
    final mediaCount = note.media.length;
    final mediaLabel = mediaCount == 0 ? '纯文字' : '$mediaCount 个媒体';
    return Row(
      children: [
        Text(
          mediaLabel,
          style: NoteTextStyles.meta.copyWith(color: palette.subtext),
        ),
        const Spacer(),
        Text(
          note.displayDate.isEmpty ? '--' : note.displayDate,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: NoteTextStyles.meta.copyWith(color: palette.subtext),
        ),
      ],
    );
  }
}
