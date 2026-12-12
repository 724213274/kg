import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/page/login/login_page.dart';

import 'note_api.dart';
import 'note_content_utils.dart';
import 'note_design.dart';
import 'note_media_carousel.dart';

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
        child: const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: NoteColors.coral,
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
              title: '你今天又进步了一点点',
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(child: Center(child: child)),
          ],
        ),
      ),
    );
  }
}

class NoteDetailContent extends StatelessWidget {
  final RenrenNote note;

  const new({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final paragraphs = noteParagraphs(note.content);
    return Scaffold(
      backgroundColor: palette.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            NoteChromeBar(
              title: '你今天又进步了一点点',
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  NoteMediaCarousel(media: note.media),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (note.subject.isNotEmpty)
                              NoteSubjectBadge(subject: note.subject),
                            if (note.subject.isNotEmpty)
                              const SizedBox(width: 12),
                            if (note.displayDate.isNotEmpty)
                              Text(
                                note.displayDate,
                                style: NoteTextStyles.meta.copyWith(
                                  color: palette.subtext,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          note.title.isEmpty ? '未命名笔记' : note.title,
                          style: NoteTextStyles.detailTitle.copyWith(
                            color: palette.text,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (paragraphs.isEmpty)
                          Text(
                            '暂无正文内容',
                            style: NoteTextStyles.body.copyWith(
                              color: palette.text,
                            ),
                          )
                        else
                          ...paragraphs.map(
                            (paragraph) => Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Text(
                                paragraph,
                                style: NoteTextStyles.body.copyWith(
                                  color: palette.text,
                                ),
                              ),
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
    );
  }
}
