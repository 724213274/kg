import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_adaptive_shell.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/common/utils/navigator_utils.dart';
import 'package:gsy_github_app_flutter/page/login/login_page.dart';

import 'note_api.dart';
import 'note_content_utils.dart';
import 'note_design.dart';
import 'note_detail_page.dart';
import 'note_favorite_card.dart';

enum NoteFavoritesResult { changed, goNotes }

typedef NoteFavoritesLoader =
    Future<RenrenNotePage> Function({String? subject, String? favoriteSort});
typedef NoteFavoriteRemover = Future<void> Function(String id);
typedef NoteFavoriteDetailOpener = Future<void> Function(RenrenNote note);

class NoteFavoritesPage extends StatefulWidget {
  final NoteFavoritesLoader? loader;
  final NoteFavoriteRemover? removeFavorite;
  final NoteFavoriteDetailOpener? openDetail;

  const new({
    super.key,
    this.loader,
    this.removeFavorite,
    this.openDetail,
  });

  @override
  State<NoteFavoritesPage> createState() => _NoteFavoritesPageState();
}

class _NoteFavoritesPageState extends State<NoteFavoritesPage> {
  final List<RenrenNote> _favorites = <RenrenNote>[];
  final Set<String> _removingIds = <String>{};
  bool _loading = true;
  bool _changed = false;
  bool _newestFirst = true;
  String _subject = '';
  String? _error;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final result = await (widget.loader?.call(
            subject: _subject,
            favoriteSort: _newestFirst ? 'desc' : 'asc',
          ) ??
          RenrenNoteApi.page(
            page: 1,
            limit: 200,
            favorite: '1',
            subject: _subject,
            favoriteSort: _newestFirst ? 'desc' : 'asc',
          ));
      if (!mounted) return;
      setState(() {
        _favorites
          ..clear()
          ..addAll(result.list);
        _sortFavorites();
        _total = result.total;
        _loading = false;
        _error = null;
      });
    } on RenrenApiException catch (error) {
      if (!mounted) return;
      if (_isAuthFailure(error)) {
        await _handleAuthFailure();
        return;
      }
      setState(() {
        _loading = false;
        _error = error.message.isEmpty ? '收藏加载失败' : error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '收藏加载失败，请稍后重试';
      });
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

  void _sortFavorites() {
    _favorites.sort((left, right) {
      final l = DateTime.tryParse(left.favoriteTime ?? '');
      final r = DateTime.tryParse(right.favoriteTime ?? '');
      final lv = l?.millisecondsSinceEpoch ?? 0;
      final rv = r?.millisecondsSinceEpoch ?? 0;
      return _newestFirst ? rv.compareTo(lv) : lv.compareTo(rv);
    });
  }

  List<RenrenNote> get _visibleFavorites {
    if (_subject.isEmpty) {
      return List<RenrenNote>.of(_favorites);
    }
    return _favorites
        .where((item) => item.subject == _subject)
        .toList(growable: false);
  }

  int _subjectCount(String subject) {
    if (subject.isEmpty) {
      return _total > _favorites.length ? _total : _favorites.length;
    }
    return _favorites.where((item) => item.subject == subject).length;
  }

  void _toggleSort() {
    setState(() {
      _newestFirst = !_newestFirst;
      _sortFavorites();
    });
  }

  void _selectSubject(String subject) {
    if (_subject == subject) return;
    setState(() => _subject = subject);
  }

  void _showMessage(String message) {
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

  Future<void> _removeFavorite(RenrenNote note) async {
    if (_removingIds.contains(note.id)) return;
    setState(() => _removingIds.add(note.id));
    try {
      if (widget.removeFavorite != null) {
        await widget.removeFavorite!(note.id);
      } else {
        await RenrenNoteApi.removeFavorite(note.id);
      }
      if (!mounted) return;
      setState(() {
        _favorites.removeWhere((item) => item.id == note.id);
        if (_total > 0) _total -= 1;
        _changed = true;
      });
      _showMessage('已取消收藏：${note.title.isEmpty ? '这条笔记' : note.title}');
    } on RenrenApiException catch (error) {
      if (!mounted) return;
      if (_isAuthFailure(error)) {
        await _handleAuthFailure();
        return;
      }
      _showMessage(error.message.isEmpty ? '取消收藏失败' : error.message);
    } catch (_) {
      if (mounted) _showMessage('取消收藏失败，请稍后重试');
    } finally {
      if (mounted) setState(() => _removingIds.remove(note.id));
    }
  }

  Future<void> _openPreview(RenrenNote note) async {
    final openDetail = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _FavoritePreviewSheet(note: note),
    );
    if (openDetail == true && mounted) {
      await _openDetail(note);
    }
  }

  Future<void> _openDetail(RenrenNote note) async {
    if (widget.openDetail != null) {
      await widget.openDetail!(note);
      return;
    }
    final page = NoteDetailPage(noteId: note.id);
    bool? changed;
    if (GSYAdaptiveNavigation.instance.canShowTwoPane(context)) {
      changed = await GSYAdaptiveNavigation.instance.openDetail<bool>(
        context,
        NavigatorUtils.pageContainer(page, context),
        routeName: 'note/${note.id}',
      );
    } else {
      changed = await Navigator.of(context, rootNavigator: true).push<bool>(
        PageRouteBuilder<bool>(
          settings: RouteSettings(name: 'note/${note.id}'),
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          pageBuilder: (routeContext, animation, secondaryAnimation) =>
              NavigatorUtils.pageContainer(page, routeContext),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.045),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    }
    if (changed == true && mounted) {
      await _load();
    }
  }

  void _goBack() {
    Navigator.of(context).pop(_changed ? NoteFavoritesResult.changed : null);
  }

  void _goNotes() {
    Navigator.of(context).pop(NoteFavoritesResult.goNotes);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final visible = _visibleFavorites;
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
            child: Column(
              children: [
                _topBar(palette),
                _summaryCard(palette),
                _filterRow(palette),
                Expanded(
                  child: RefreshIndicator(
                    color: palette.primary,
                    onRefresh: _load,
                    child: _buildBody(context, palette, visible),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(NoteThemeData palette) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 16, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: '返回我的',
            onPressed: _goBack,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: palette.text,
              size: 19,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KNOWLEDGE BOOKMARKS',
                  style: TextStyle(
                    color: palette.textMuted,
                    fontSize: 9.6,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '我的收藏',
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            key: const ValueKey<String>('favorites-sort'),
            onTap: _toggleSort,
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _newestFirst ? '最近收藏' : '最早收藏',
                    style: TextStyle(
                      color: palette.subtext,
                      fontSize: 10.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: palette.textMuted,
                    size: 15,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(NoteThemeData palette) {
    final count = _subjectCount('');
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 13, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(23),
        boxShadow: NoteMetrics.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: NoteColors.warmGradient,
              borderRadius: BorderRadius.circular(15),
              boxShadow: NoteMetrics.floatingShadow,
            ),
            child: const Icon(
              Icons.bookmark_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '你的知识书签',
                  style: TextStyle(
                    color: const Color(0xFFCE5F22),
                    fontSize: 9.9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$count',
                        style: TextStyle(
                          color: palette.primary,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      TextSpan(
                        text: '  篇收藏',
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '把常看、常用的重点留在这里',
                  style: TextStyle(
                    color: palette.textMuted,
                    fontSize: 10.4,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 43,
            height: 43,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            ),
            child: Text(
              '$count/$count',
              style: TextStyle(
                color: palette.primary,
                fontSize: 10.8,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterRow(NoteThemeData palette) {
    final items = <({String label, String value})>[
      (label: '全部', value: ''),
      (label: '行测', value: '行测'),
      (label: '申论', value: '申论'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index += 1) ...[
            _filterChip(
              palette,
              label: items[index].label,
              value: items[index].value,
              count: _subjectCount(items[index].value),
            ),
            if (index != items.length - 1) const SizedBox(width: 7),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(
    NoteThemeData palette, {
    required String label,
    required String value,
    required int count,
  }) {
    final active = _subject == value;
    return GestureDetector(
      key: ValueKey<String>('favorites-filter-${value.isEmpty ? 'all' : value}'),
      onTap: () => _selectSubject(value),
      child: Container(
        height: 31,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: active ? palette.text : palette.surface,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: active ? palette.text : palette.border),
          boxShadow: active ? NoteMetrics.softShadow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: active ? palette.background : palette.subtext,
                fontSize: 11.6,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '$count',
              style: TextStyle(
                color: active
                    ? palette.background.withAlpha(170)
                    : palette.textMuted,
                fontSize: 9.6,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NoteThemeData palette,
    List<RenrenNote> visible,
  ) {
    if (_loading && _favorites.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 320,
            child: Center(
              child: CircularProgressIndicator(color: palette.primary),
            ),
          ),
        ],
      );
    }
    if (_error != null && _favorites.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 90, 28, 28),
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: 44,
            color: palette.textMuted,
          ),
          const SizedBox(height: 14),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.subtext, fontSize: 13.2),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(onPressed: _load, child: const Text('重新加载')),
          ),
        ],
      );
    }
    if (visible.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 62, 28, 28),
        children: [
          _emptyState(palette),
        ],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final note = visible[index];
        return NoteFavoriteCard(
          key: ValueKey<String>('favorite-${note.id}'),
          note: note,
          removing: _removingIds.contains(note.id),
          onTap: () => _openPreview(note),
          onRemove: () => _removeFavorite(note),
        );
      },
    );
  }

  Widget _emptyState(NoteThemeData palette) {
    final filteredEmpty = _subject.isNotEmpty && _favorites.isNotEmpty;
    return Column(
      children: [
        Container(
          width: 116,
          height: 116,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(38),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.primarySoft, palette.accentSoft],
            ),
            border: Border.all(color: palette.primary.withAlpha(18)),
          ),
          child: Icon(
            Icons.bookmark_border_rounded,
            size: 46,
            color: palette.primary2,
          ),
        ),
        const SizedBox(height: 31),
        Text(
          filteredEmpty ? '这个科目还没有收藏' : '还没有收藏笔记',
          style: TextStyle(
            color: palette.text,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          filteredEmpty
              ? '切换其他科目，或回到笔记详情把喜欢的内容收藏起来。'
              : '在笔记详情点亮书签，重点内容就会出现在这里，方便随时回来复习。',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.subtext,
            fontSize: 12.2,
            height: 1.75,
          ),
        ),
        if (!filteredEmpty) ...[
          const SizedBox(height: 18),
          GestureDetector(
            key: const ValueKey<String>('favorites-go-notes'),
            onTap: _goNotes,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: NoteColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: NoteMetrics.softShadow,
              ),
              child: const Text(
                '去笔记列表看看',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FavoritePreviewSheet extends StatelessWidget {
  final RenrenNote note;

  const new({required this.note});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final body = plainNoteText(note.content);
    final excerpt = body.isEmpty ? note.summary : body;
    final safeExcerpt = excerpt.length > 150
        ? '${excerpt.substring(0, 150)}…'
        : excerpt;
    final title = note.title.isEmpty ? '未命名笔记' : note.title;
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        padding: const EdgeInsets.fromLTRB(18, 9, 18, 22),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x42151A36),
              blurRadius: 48,
              offset: Offset(0, -24),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: '关闭收藏预览',
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 17,
                        color: palette.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      '收藏笔记预览',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    height: 25,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: palette.accentSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bookmark_rounded,
                          size: 12,
                          color: Color(0xFFD86430),
                        ),
                        SizedBox(width: 3),
                        Text(
                          '已收藏',
                          style: TextStyle(
                            color: Color(0xFFD86430),
                            fontSize: 10.4,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              NoteSubjectBadge(subject: note.subject),
              const SizedBox(height: 12),
              Text(
                title,
                style: NoteTextStyles.detailTitle.copyWith(
                  color: palette.text,
                  fontFamily: NoteTextStyles.serifFamily,
                ),
              ),
              if (note.summary.trim().isNotEmpty) ...[
                const SizedBox(height: 13),
                Text(
                  note.summary.trim(),
                  style: TextStyle(
                    color: palette.subtext,
                    fontSize: 13.3,
                    height: 1.86,
                  ),
                ),
              ],
              if (safeExcerpt.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [palette.primarySoft, palette.accentSoft],
                    ),
                    border: Border.all(color: palette.primary.withAlpha(20)),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '复习摘录\n',
                          style: TextStyle(
                            color: palette.primary,
                            fontSize: 12.4,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: safeExcerpt,
                          style: TextStyle(
                            color: palette.subtext,
                            fontSize: 12.2,
                            height: 1.76,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 15),
              Row(
                children: [
                  Icon(
                    Icons.bookmark_rounded,
                    size: 14,
                    color: palette.accent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '来自你的收藏夹 · 收藏于 ${note.favoriteDisplayDate}',
                    style: TextStyle(
                      color: palette.textMuted,
                      fontSize: 10.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const ValueKey<String>('favorite-preview-open-detail'),
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '打开完整笔记',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, size: 18),
                    ],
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
