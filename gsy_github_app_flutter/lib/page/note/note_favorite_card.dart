import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note_api.dart';
import 'note_content_utils.dart';
import 'note_design.dart';

class NoteFavoriteCard extends StatelessWidget {
  final RenrenNote note;
  final bool removing;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const new({
    super.key,
    required this.note,
    required this.removing,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final title = note.title.isEmpty ? '未命名笔记' : note.title;
    final summary = note.summary.trim().isNotEmpty
        ? note.summary.trim()
        : plainNoteText(note.content);
    final images = note.media.where((item) => item.type != 'video').length;
    final videos = note.media.where((item) => item.type == 'video').length;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: removing ? 0 : 1,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 220),
        scale: removing ? 0.98 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: NoteMetrics.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: removing ? null : onTap,
                splashColor: Colors.transparent,
                highlightColor: palette.primary.withAlpha(8),
                hoverColor: Colors.transparent,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 18,
                      bottom: 18,
                      width: 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: NoteColors.warmGradient,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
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
                              _bookmarkButton(palette),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: NoteTextStyles.cardTitle.copyWith(
                              color: palette.text,
                              fontSize: 16.4,
                            ),
                          ),
                          if (summary.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: NoteTextStyles.summary.copyWith(
                                color: palette.subtext,
                                fontSize: 12.3,
                              ),
                            ),
                          ],
                          const SizedBox(height: 9),
                          Row(
                            children: [
                              if (images > 0)
                                _mediaChip(
                                  palette,
                                  Icons.image_outlined,
                                  '$images 图',
                                ),
                              if (images > 0 && videos > 0)
                                const SizedBox(width: 5),
                              if (videos > 0)
                                _mediaChip(
                                  palette,
                                  Icons.videocam_outlined,
                                  '$videos 视频',
                                ),
                              const Spacer(),
                              Icon(
                                Icons.bookmark_rounded,
                                size: 12,
                                color: palette.accent,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '收藏于 ${note.favoriteDisplayDate}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.textMuted,
                                    fontSize: 10.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bookmarkButton(NoteThemeData palette) {
    return GestureDetector(
      key: ValueKey<String>('favorite-remove-${note.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: removing ? null : onRemove,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.accentSoft,
          borderRadius: BorderRadius.circular(11),
        ),
        child: removing
            ? SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: palette.accent,
                ),
              )
            : Icon(
                Icons.bookmark_rounded,
                size: 17,
                color: palette.accent,
              ),
      ),
    );
  }

  Widget _mediaChip(NoteThemeData palette, IconData icon, String label) {
    return Container(
      height: 23,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: palette.soft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: palette.subtext),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              color: palette.subtext,
              fontSize: 10.2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
