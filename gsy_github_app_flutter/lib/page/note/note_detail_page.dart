import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/page/login/login_page.dart';

import 'note_api.dart';
import 'note_content_utils.dart';
import 'note_delete_dialog.dart';
import 'note_design.dart';
import 'note_media_carousel.dart';
import 'note_read_aloud_bar.dart';
import 'note_rich_text_view.dart';
import 'note_upload_dialog.dart';

class NoteDetailPage extends StatefulWidget {
  final String noteId;

  const new({super.key, required this.noteId});

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  RenrenNote? _note;
  String? _error;
  bool _loading = true;
  bool _redirectingToLogin = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await RenrenNoteApi.page(
        page: 1,
        limit: 1,
        id: widget.noteId,
      );
      if (!mounted) return;
      if (result.list.isEmpty) {
        setState(() => _error = '笔记不存在或已删除');
        return;
      }
      setState(() => _note = result.list.first);
    } catch (error) {
      if (!mounted) return;
      if (error is RenrenApiException && _isAuthFailure(error)) {
        await RenrenApi.clearLocalSession();
        if (!mounted || _redirectingToLogin) return;
        _redirectingToLogin = true;
        Navigator.of(
          context,
          rootNavigator: true,
        ).pushReplacementNamed(LoginPage.sName);
        return;
      }
      setState(() => _error = '笔记加载失败，请稍后重试');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _isAuthFailure(RenrenApiException error) {
    final message = error.message;
    return error.code == 401 ||
        error.code == 403 ||
        message.contains('token失效') ||
        message.contains('登录已失效') ||
        message.contains('重新登录') ||
        message.contains('未授权');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return _DetailStateScaffold(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.noteTheme.primary,
          ),
        ),
      );
    }
    if (_error != null || _note == null) {
      return _DetailStateScaffold(
        child: NoteEmptyState(
          title: '无法打开这条笔记',
          message: _error ?? '笔记加载失败',
          onRetry: _load,
        ),
      );
    }
    return NoteDetailContent(note: _note!);
  }
}

class _DetailStateScaffold extends StatelessWidget {
  final Widget child;

  const new({required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            NoteChromeBar(
              title: '笔记详情',
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(child: Center(child: child)),
          ],
        ),
      ),
    );
  }
}

enum _DetailAction { copy, edit, delete }

class NoteDetailContent extends StatefulWidget {
  final RenrenNote note;

  const new({super.key, required this.note});

  @override
  State<NoteDetailContent> createState() => _NoteDetailContentState();
}

class _NoteDetailContentState extends State<NoteDetailContent> {
  late RenrenNote _note;
  late bool _favorited;
  late int _favoriteCount;
  bool _favoriteBusy = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _note = widget.note;
    _favorited = widget.note.favorited;
    _favoriteCount = widget.note.favoriteCount;
  }

  @override
  void didUpdateWidget(covariant NoteDetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.note, widget.note)) {
      _note = widget.note;
      _favorited = widget.note.favorited;
      _favoriteCount = widget.note.favoriteCount;
    }
  }

  bool _isAuthFailure(RenrenApiException error) {
    final message = error.message;
    return error.code == 401 ||
        error.code == 403 ||
        message.contains('token失效') ||
        message.contains('登录已失效') ||
        message.contains('重新登录') ||
        message.contains('未授权');
  }

  Future<void> _handleAuthFailure() async {
    await RenrenApi.clearLocalSession();
    if (!mounted) return;
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushReplacementNamed(LoginPage.sName);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          backgroundColor: const Color(0xE6131A2D),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  Future<void> _toggleFavorite() async {
    if (_favoriteBusy) return;
    setState(() => _favoriteBusy = true);
    try {
      final result = await RenrenNoteApi.toggleFavorite(_note.id);
      if (!mounted) return;
      final favorited =
          result['favorited'] == true ||
          result['favorited'].toString() == 'true';
      final count =
          int.tryParse(result['favoriteCount']?.toString() ?? '') ??
          (_favorited ? _favoriteCount - 1 : _favoriteCount + 1);
      setState(() {
        _favorited = favorited;
        _favoriteCount = count < 0 ? 0 : count;
        _changed = true;
      });
      _showMessage(favorited ? '已收藏' : '已取消收藏');
    } on RenrenApiException catch (error) {
      if (_isAuthFailure(error)) {
        await _handleAuthFailure();
        return;
      }
      _showMessage(error.message.isEmpty ? '收藏操作失败' : error.message);
    } catch (_) {
      _showMessage('收藏操作失败，请稍后重试');
    } finally {
      if (mounted) setState(() => _favoriteBusy = false);
    }
  }

  Future<void> _reloadNote() async {
    try {
      final result = await RenrenNoteApi.page(page: 1, limit: 1, id: _note.id);
      if (!mounted || result.list.isEmpty) return;
      final updated = result.list.first;
      setState(() {
        _note = updated;
        _favorited = updated.favorited;
        _favoriteCount = updated.favoriteCount;
        _changed = true;
      });
    } on RenrenApiException catch (error) {
      if (_isAuthFailure(error)) {
        await _handleAuthFailure();
      }
    } catch (_) {
      // Keep current content when refresh fails after editing.
    }
  }

  Future<void> _openEdit() async {
    final result = await Navigator.of(context, rootNavigator: true)
        .push<NoteUploadResult>(
          MaterialPageRoute<NoteUploadResult>(
            builder: (_) => NoteUploadDialog(initialNote: _note),
          ),
        );
    if (!mounted) return;
    if (result == NoteUploadResult.authExpired) {
      await _handleAuthFailure();
      return;
    }
    if (result == NoteUploadResult.updated) {
      await _reloadNote();
    }
  }

  Future<void> _deleteNote() async {
    final confirmed = await showNoteDeleteDialog(context, title: _note.title);
    if (!confirmed || !mounted) return;
    try {
      await RenrenNoteApi.delete(_note.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on RenrenApiException catch (error) {
      if (_isAuthFailure(error)) {
        await _handleAuthFailure();
        return;
      }
      _showMessage(error.message.isEmpty ? '删除失败，请稍后重试' : error.message);
    } catch (_) {
      _showMessage('删除失败，请稍后重试');
    }
  }

  Future<void> _copyContent() async {
    final text = plainNoteText(_note.content);
    await Clipboard.setData(
      ClipboardData(text: text.isEmpty ? _note.title : text),
    );
    if (mounted) _showMessage('正文已复制');
  }

  Future<void> _openMore() async {
    final action = await showModalBottomSheet<_DetailAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final palette = sheetContext.noteTheme;
        return SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: NoteMetrics.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 10),
                _MoreSheetItem(
                  icon: Icons.copy_rounded,
                  label: '复制正文',
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_DetailAction.copy),
                ),
                _MoreSheetItem(
                  icon: Icons.edit_outlined,
                  label: '编辑笔记',
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_DetailAction.edit),
                ),
                _MoreSheetItem(
                  icon: Icons.delete_outline_rounded,
                  label: '删除笔记',
                  danger: true,
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_DetailAction.delete),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _DetailAction.copy:
        await _copyContent();
        break;
      case _DetailAction.edit:
        await _openEdit();
        break;
      case _DetailAction.delete:
        await _deleteNote();
        break;
    }
  }

  void _goBack() {
    Navigator.of(context).maybePop(_changed);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final body = _note.content.trim();
    final displayTitle = _note.title.isEmpty ? '未命名笔记' : _note.title;
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: NoteMetrics.contentMaxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (_note.media.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: NoteMediaCarousel(
                      media: _note.media,
                      isFavorite: _favorited,
                      onBack: _goBack,
                      onBookmark: _favoriteBusy ? null : _toggleFavorite,
                      onMore: _openMore,
                    ),
                  )
                else
                  NoteChromeBar(
                    title: '笔记详情',
                    onBack: _goBack,
                    trailing: IconButton(
                      tooltip: '更多',
                      onPressed: _openMore,
                      icon: Icon(Icons.more_horiz_rounded, color: palette.text),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (_note.subject.isNotEmpty)
                            NoteSubjectBadge(subject: _note.subject),
                          if (_note.subject.isNotEmpty &&
                              _note.status.isNotEmpty)
                            const SizedBox(width: 8),
                          if (_note.status.isNotEmpty)
                            NoteStatusLabel(status: _note.status),
                          const Spacer(),
                          if (_favoriteCount > 0) ...[
                            Icon(
                              _favorited
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 14,
                              color: palette.textMuted,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '$_favoriteCount',
                              style: TextStyle(
                                color: palette.textMuted,
                                fontSize: 11.2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            _note.displayDate.isEmpty
                                ? '--'
                                : _note.displayDate,
                            style: TextStyle(
                              color: palette.textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        displayTitle,
                        style: NoteTextStyles.detailTitle.copyWith(
                          color: palette.text,
                        ),
                      ),
                      const SizedBox(height: 12),
                      NoteReadAloudBar(
                        title: displayTitle,
                        plainText: plainNoteText(_note.content),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: NoteMetrics.cardShadow,
                        ),
                        child: body.isEmpty
                            ? Text(
                                '暂无正文内容',
                                style: NoteTextStyles.body.copyWith(
                                  color: palette.subtext,
                                ),
                              )
                            : NoteRichTextView(html: body),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              palette.primarySoft,
                              palette.background,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: palette.primary.withAlpha(30),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                gradient: NoteColors.primaryGradient,
                                shape: BoxShape.circle,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x404C5BFF),
                                    blurRadius: 16,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.auto_awesome_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '复习小贴士',
                                    style: TextStyle(
                                      color: palette.primary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '把结构抄成三行提纲：总—分—总，每个分论点配一个关键词，考场上按提纲补充材料。',
                                    style: TextStyle(
                                      color: palette.subtext,
                                      fontSize: 12.3,
                                      height: 1.65,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoreSheetItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final color = danger ? NoteColors.danger : palette.text;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: danger
                      ? NoteColors.danger.withAlpha(18)
                      : palette.primarySoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: danger ? NoteColors.danger : palette.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
