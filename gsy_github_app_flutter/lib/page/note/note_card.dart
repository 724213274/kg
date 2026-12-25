import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note_api.dart';
import 'note_content_utils.dart';
import 'note_design.dart';

enum _NoteMenuAction { edit, delete }

class NoteCard extends StatelessWidget {
  final RenrenNote note;
  final String summary;
  final bool featured;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const new({
    super.key,
    required this.note,
    required this.summary,
    this.featured = false,
    this.onEdit,
    this.onDelete,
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
        borderRadius: BorderRadius.circular(NoteMetrics.cardRadius),
        boxShadow: NoteMetrics.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (note.subject.isNotEmpty) ...[
                  NoteSubjectBadge(subject: note.subject),
                  const SizedBox(width: 8),
                ],
                if (note.status.isNotEmpty)
                  NoteStatusLabel(status: note.status),
                const Spacer(),
                if (onEdit != null || onDelete != null)
                  _buildMoreButton(palette),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: NoteTextStyles.cardTitle.copyWith(color: palette.text),
            ),
            const SizedBox(height: 5),
            Text(
              summaryText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: NoteTextStyles.summary.copyWith(color: palette.subtext),
            ),
            const SizedBox(height: 10),
            _meta(palette),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreButton(NoteThemeData palette) {
    return PopupMenuButton<_NoteMenuAction>(
      key: ValueKey<String>('note-card-more-${note.id}'),
      tooltip: '更多操作',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 148, maxWidth: 184),
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: const Color(0x33273859),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (action) {
        if (action == _NoteMenuAction.edit) {
          onEdit?.call();
        } else {
          onDelete?.call();
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<_NoteMenuAction>>[
        PopupMenuItem<_NoteMenuAction>(
          value: _NoteMenuAction.edit,
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 16, color: palette.primary),
              const SizedBox(width: 8),
              const Text(
                '编辑笔记',
                style: TextStyle(
                  color: Color(0xFF36405C),
                  fontSize: 12.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(height: 1),
        PopupMenuItem<_NoteMenuAction>(
          value: _NoteMenuAction.delete,
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(
                Icons.delete_outline_rounded,
                size: 16,
                color: palette.danger,
              ),
              const SizedBox(width: 8),
              const Text(
                '删除笔记',
                style: TextStyle(
                  color: NoteColors.danger,
                  fontSize: 12.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: palette.soft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.more_horiz_rounded,
          size: 18,
          color: Color(0xFF707A96),
        ),
      ),
    );
  }

  Widget _meta(NoteThemeData palette) {
    final images = note.media.where((item) => item.type != 'video').length;
    final videos = note.media.where((item) => item.type == 'video').length;
    return Row(
      children: [
        if (images > 0) _mediaChip(palette, Icons.image_outlined, '$images 图'),
        if (images > 0 && videos > 0) const SizedBox(width: 6),
        if (videos > 0)
          _mediaChip(palette, Icons.videocam_outlined, '$videos 视频'),
        const Spacer(),
        Text(
          note.displayDate.isEmpty ? '--' : note.displayDate,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: palette.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _mediaChip(NoteThemeData palette, IconData icon, String label) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: palette.soft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF6D7690)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6D7690),
              fontSize: 10.8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
