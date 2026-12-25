import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_adaptive_shell.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/common/utils/navigator_utils.dart';

import 'note_api.dart';
import 'note_card.dart';
import 'note_content_utils.dart';
import 'note_delete_dialog.dart';
import 'note_design.dart';
import 'note_detail_page.dart';
import 'note_scroll_behavior.dart';
import 'note_swipe_actions.dart';
import 'note_upload_dialog.dart';

/// First home tab: notes from renren-admin `/note/page`.
class NotePage extends StatefulWidget {
  const new({super.key});

  @override
  NotePageState createState() => NotePageState();
}

class NotePageState extends State<NotePage> with AutomaticKeepAliveClientMixin {
  static const int _limit = 10;
  static const List<String> _defaultRecent = <String>['城乡基层治理', '资料分析', '增长率'];
  static const List<String> _defaultHot = <String>['申论', '行测', '语句衔接'];

  final ScrollController scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final List<RenrenNote> _notes = <RenrenNote>[];

  bool _loading = false;
  bool _loadingMore = false;
  bool _redirectingToLogin = false;
  String? _error;
  String _subject = '';
  String _status = '';
  String _keyword = '';
  bool _searchOpen = false;
  int _page = 1;
  int _total = 0;
  int _overviewTotal = 0;
  int _overviewWeeklyActiveDays = 0;
  List<String> _recentKeywords = List<String>.of(_defaultRecent);
  List<String> _hotKeywords = List<String>.of(_defaultHot);
  String? _openSwipeNoteId;
  Timer? _searchDebounce;

  bool get _hasMore => _notes.length < _total;

  int get _weeklyActiveDays {
    return _countWeeklyActiveDays(_notes);
  }

  int _countWeeklyActiveDays(List<RenrenNote> notes) {
    if (notes.isEmpty) return 0;
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final end = start.add(const Duration(days: 7));
    final dates = notes
        .map((note) => DateTime.tryParse(note.displayDate))
        .whereType<DateTime>()
        .where((date) => !date.isBefore(start) && date.isBefore(end))
        .map((date) => '${date.year}-${date.month}-${date.day}')
        .toSet();
    return dates.length.clamp(1, 7).toInt();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load(refresh: true);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void toggleSearch() {
    if (!_searchOpen) {
      // 与原型一致：只展开内联搜索区，不自动聚焦弹键盘。
      setState(() => _searchOpen = true);
      unawaited(_loadSearchSuggestions());
      return;
    }
    final hadKeyword = _keyword.isNotEmpty;
    _searchFocusNode.unfocus();
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchOpen = false;
      if (hadKeyword) _keyword = '';
    });
    if (hadKeyword) {
      _load(refresh: true);
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      final keyword = value.trim();
      if (!mounted || keyword == _keyword) return;
      setState(() => _keyword = keyword);
      _load(refresh: true);
    });
  }

  void _applyKeyword(String value) {
    final keyword = value.trim();
    _searchFocusNode.unfocus();
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    _searchDebounce?.cancel();
    if (!mounted) return;
    setState(() => _keyword = keyword);
    _load(refresh: true);
    unawaited(_recordSearchKeyword(keyword));
  }

  Future<void> _loadSearchSuggestions() async {
    try {
      final result = await RenrenNoteApi.searchSuggestions();
      if (!mounted) return;
      setState(() {
        _recentKeywords = result.recent.isEmpty
            ? _recentKeywords
            : List<String>.of(result.recent);
        _hotKeywords = result.hot.isEmpty
            ? List<String>.of(_defaultHot)
            : List<String>.of(result.hot);
      });
    } catch (_) {
      // Keep local fallback words when suggestions are unavailable.
    }
  }

  Future<void> _recordSearchKeyword(String value) async {
    final keyword = value.trim();
    if (keyword.isEmpty) return;
    if (mounted) {
      setState(() {
        _recentKeywords = <String>[
          keyword,
          ..._recentKeywords.where((item) => item != keyword),
        ].take(6).toList(growable: false);
      });
    }
    try {
      await RenrenNoteApi.recordSearchHistory(keyword);
    } catch (_) {
      // Search still works when history cannot be persisted.
    }
  }

  void _clearKeyword() {
    _searchController.clear();
    _searchDebounce?.cancel();
    if (!mounted) return;
    setState(() => _keyword = '');
    _load(refresh: true);
    _searchFocusNode.requestFocus();
  }

  void scrollToTop() {
    if (!scrollController.hasClients) return;
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 560),
      curve: Curves.easeOutCubic,
    );
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_openSwipeNoteId != null && notification is ScrollUpdateNotification) {
      setState(() => _openSwipeNoteId = null);
    }
    if (_loading || _loadingMore || !_hasMore) return false;
    if (notification.metrics.extentAfter < 180) {
      _load();
    }
    return false;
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

  Future<void> _load({bool refresh = false}) async {
    if (_loading || _loadingMore) return;
    setState(() {
      if (refresh) {
        _loading = true;
        _error = null;
        _page = 1;
        _openSwipeNoteId = null;
      } else {
        _loadingMore = true;
      }
    });

    try {
      final result = await RenrenNoteApi.page(
        page: refresh ? 1 : _page,
        limit: _limit,
        keyword: _keyword,
        subject: _subject,
        status: _status,
      );
      if (!mounted) return;
      setState(() {
        if (refresh) _notes.clear();
        _notes.addAll(result.list);
        _total = result.total;
        if (refresh &&
            _subject.isEmpty &&
            _status.isEmpty &&
            _keyword.isEmpty) {
          _overviewTotal = result.total;
          _overviewWeeklyActiveDays = _weeklyActiveDays;
        }
        _page = (refresh ? 1 : _page) + 1;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      if (error is RenrenApiException && _isAuthFailure(error)) {
        await RenrenApi.clearLocalSession();
        if (!mounted) return;
        if (!_redirectingToLogin) {
          _redirectingToLogin = true;
          NavigatorUtils.goLogin(context);
        }
        return;
      }
      setState(() {
        _error = error is RenrenApiException ? error.message : '笔记加载失败，请稍后重试';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _showUploadPage() async {
    final result = await _openNotePage<NoteUploadResult>(
      const NoteUploadDialog(),
      'note/upload',
    );
    if (!mounted) return;
    if (result == NoteUploadResult.authExpired) {
      if (!_redirectingToLogin) {
        _redirectingToLogin = true;
        NavigatorUtils.goLogin(context);
      }
      return;
    }
    if (result == NoteUploadResult.created) {
      await _load(refresh: true);
    }
  }

  Future<void> _editNote(RenrenNote note) async {
    if (!mounted) return;
    final result = await _openNotePage<NoteUploadResult>(
      NoteUploadDialog(initialNote: note),
      'note/${note.id}/edit',
    );
    if (!mounted) return;
    if (result == NoteUploadResult.authExpired) {
      if (!_redirectingToLogin) {
        _redirectingToLogin = true;
        NavigatorUtils.goLogin(context);
      }
      return;
    }
    if (result == NoteUploadResult.created ||
        result == NoteUploadResult.updated) {
      await _load(refresh: true);
    }
  }

  void _handleNoteTap(RenrenNote note) {
    if (note.isDraft) {
      unawaited(_editNote(note));
      return;
    }
    _openNoteDetail(note);
  }

  Future<bool> _deleteNote(RenrenNote note) async {
    final confirmed = await showNoteDeleteDialog(context, title: note.title);
    if (!confirmed || !mounted) return false;

    try {
      await RenrenNoteApi.delete(note.id);
      return true;
    } on RenrenApiException catch (error) {
      if (_isAuthFailure(error)) {
        await RenrenApi.clearLocalSession();
        if (!mounted || _redirectingToLogin) return false;
        _redirectingToLogin = true;
        NavigatorUtils.goLogin(context);
        return false;
      }
      if (mounted) _showNoteMessage(error.message);
      return false;
    } catch (_) {
      if (mounted) _showNoteMessage('删除失败，请稍后重试');
      return false;
    }
  }

  Future<void> _deleteFromMenu(RenrenNote note) async {
    final removed = await _deleteNote(note);
    if (removed && mounted) _removeDeletedNote(note);
  }

  void _removeDeletedNote(RenrenNote note) {
    if (!mounted) return;
    setState(() {
      _notes.removeWhere((item) => item.id == note.id);
      if (_total > 0) _total -= 1;
      if (_overviewTotal > 0) _overviewTotal -= 1;
      if (_openSwipeNoteId == note.id) _openSwipeNoteId = null;
    });
    _showNoteMessage('笔记已删除');
  }

  void _showNoteMessage(String message) {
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

  void _openNoteDetail(RenrenNote note) {
    final detail = NoteDetailPage(noteId: note.id);
    unawaited(
      _openNotePage<bool>(detail, 'note/${note.id}').then((changed) {
        if (changed == true && mounted) {
          _load(refresh: true);
        }
      }),
    );
  }

  Future<T?> _openNotePage<T extends Object?>(Widget page, String routeName) {
    if (GSYAdaptiveNavigation.instance.canShowTwoPane(context)) {
      return GSYAdaptiveNavigation.instance.openDetail<T>(
        context,
        NavigatorUtils.pageContainer(page, context),
        routeName: routeName,
      );
    }
    return Navigator.of(context, rootNavigator: true).push<T>(
      PageRouteBuilder<T>(
        settings: RouteSettings(name: routeName),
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

  void _selectSubject(String value) {
    if (_subject == value) return;
    setState(() => _subject = value);
    _load(refresh: true);
  }

  void _selectStatus(String value) {
    if (_status == value) return;
    setState(() => _status = value);
    _load(refresh: true);
  }

  Widget _renderNoteItem(
    BuildContext context,
    RenrenNote note, {
    required bool featured,
  }) {
    final summary = note.summary.isNotEmpty
        ? note.summary
        : plainNoteText(note.content);
    return _NoteEntryReveal(
      key: ValueKey<String>('note-entry-${note.id}'),
      child: NoteSwipeActionTile(
        key: ValueKey<String>('note-swipe-${note.id}'),
        open: _openSwipeNoteId == note.id,
        showEdit: !note.isDraft,
        onOpenRequested: () {
          if (_openSwipeNoteId == note.id) return;
          setState(() => _openSwipeNoteId = note.id);
        },
        onTap: () => _handleNoteTap(note),
        onEdit: () => unawaited(_editNote(note)),
        onDelete: () => _deleteNote(note),
        onDeleted: () => _removeDeletedNote(note),
        child: NoteCard(
          note: note,
          summary: summary,
          featured: featured,
          onEdit: () => unawaited(_editNote(note)),
          onDelete: () => unawaited(_deleteFromMenu(note)),
        ),
      ),
    );
  }

  Widget _buildState(BuildContext context) {
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: context.noteTheme.primary,
            ),
          ),
        ),
      );
    }
    if (_error != null) {
      return NoteEmptyState(
        title: '笔记加载失败',
        message: '请稍后重试',
        onRetry: () => _load(refresh: true),
      );
    }
    final searching = _keyword.isNotEmpty;
    return NoteEmptyState(
      title: searching ? '没有找到笔记' : '还没有笔记',
      message: searching ? '换个关键词，或调整筛选条件。' : '记录下今天最重要的一条学习线索。',
    );
  }

  Widget _buildLoadMoreError() {
    final palette = context.noteTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
      child: Center(
        child: TextButton(
          onPressed: _load,
          style: TextButton.styleFrom(foregroundColor: palette.primary),
          child: const Text('加载失败，点击重试'),
        ),
      ),
    );
  }

  Widget _buildSearchPanel() {
    final palette = context.noteTheme;
    final hasText = _searchController.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        key: const ValueKey<String>('note-search-panel'),
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.primary.withAlpha(36)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x12273859),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 17,
                          color: palette.textMuted,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            autofocus: false,
                            onChanged: _onSearchChanged,
                            onSubmitted: (value) {
                              final keyword = value.trim();
                              if (keyword.isEmpty) return;
                              _searchDebounce?.cancel();
                              if (mounted) {
                                setState(() => _keyword = keyword);
                                _load(refresh: true);
                              }
                              unawaited(_recordSearchKeyword(keyword));
                            },
                            textInputAction: TextInputAction.search,
                            style: TextStyle(
                              color: palette.text,
                              fontSize: 13.6,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              hintText: '搜索笔记标题、正文或科目',
                              hintStyle: TextStyle(
                                color: palette.textMuted,
                                fontSize: 13.6,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                        if (hasText)
                          GestureDetector(
                            onTap: _clearKeyword,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE4E8F3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 13,
                                color: palette.subtext,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: toggleSearch,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    child: Text(
                      '取消',
                      style: TextStyle(
                        color: palette.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              child: hasText
                  ? _buildSearchMeta(palette)
                  : _buildQuickKeywords(palette),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchMeta(NoteThemeData palette) {
    final count = _total;
    return Container(
      key: const ValueKey<String>('note-search-meta'),
      padding: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.border.withAlpha(180))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(color: palette.subtext, fontSize: 11.4),
                children: [
                  const TextSpan(text: '找到 '),
                  TextSpan(
                    text: count > 0 ? '$count' : '0',
                    style: TextStyle(
                      color: palette.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: ' 篇相关笔记'),
                ],
              ),
            ),
          ),
          Text(
            '结果已在下方筛出',
            style: TextStyle(color: palette.textMuted, fontSize: 11.2),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickKeywords(NoteThemeData palette) {
    return Wrap(
      key: const ValueKey<String>('note-search-quick'),
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('最近', style: TextStyle(color: palette.textMuted, fontSize: 10.8)),
        for (final word in _recentKeywords) _quickChip(palette, word, false),
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Text(
            '热门',
            style: TextStyle(color: palette.textMuted, fontSize: 10.8),
          ),
        ),
        for (final word in _hotKeywords) _quickChip(palette, word, true),
      ],
    );
  }

  Widget _quickChip(NoteThemeData palette, String word, bool hot) {
    return GestureDetector(
      onTap: () => _applyKeyword(word),
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: hot ? palette.accentSoft : palette.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hot ? palette.accent.withAlpha(56) : palette.border,
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            word,
            style: TextStyle(
              color: hot ? const Color(0xFFCE5F22) : const Color(0xFF4E5873),
              fontSize: 11.2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final palette = context.noteTheme;
    // Scaffold 会把底部导航高度叠进 padding，定位 FAB 时只能取系统 viewPadding。
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: NoteMetrics.contentMaxWidth,
                  ),
                  child: ColoredBox(
                    color: palette.background,
                    child: NoteRefreshSurface(
                      lockScroll: false,
                      controller: scrollController,
                      color: palette.primary,
                      backgroundColor: palette.background,
                      onRefresh: () => _load(refresh: true),
                      onNotification: _onScrollNotification,
                      slivers: <Widget>[
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              NoteWeeklySummary(
                                total: _overviewTotal,
                                activeDays: _overviewWeeklyActiveDays,
                                onSearch: toggleSearch,
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: _searchOpen
                                    ? _buildSearchPanel()
                                    : const SizedBox(
                                        width: double.infinity,
                                        height: 0,
                                      ),
                              ),
                            ],
                          ),
                        ),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _NoteFilterHeaderDelegate(
                            backgroundColor: palette.background,
                            shadowColor: palette.border.withAlpha(120),
                            child: NoteFilterStack(
                              subject: _subject,
                              status: _status,
                              onSubjectChanged: _selectSubject,
                              onStatusChanged: _selectStatus,
                            ),
                          ),
                        ),
                        if (_notes.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _buildState(context),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                            sliver: SliverList.builder(
                              itemCount:
                                  _notes.length + (_error == null ? 0 : 1),
                              itemBuilder: (context, index) {
                                if (index >= _notes.length) {
                                  return _buildLoadMoreError();
                                }
                                return _renderNoteItem(
                                  context,
                                  _notes[index],
                                  featured:
                                      _notes.length != 2 && index == 0,
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 128 + bottomInset,
            child: _NoteGradientFab(
              onTap: _loading ? null : _showUploadPage,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteEntryReveal extends StatelessWidget {
  final Widget child;

  const new({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _NoteGradientFab extends StatelessWidget {
  final VoidCallback? onTap;

  const new({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey<String>('note-add-fab'),
      onTap: onTap,
      child: Container(
        width: 62,
        height: 62,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(232),
          shape: BoxShape.circle,
          boxShadow: NoteMetrics.floatingShadow,
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: NoteColors.warmGradient,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.add_rounded,
            color: Colors.white.withAlpha(onTap == null ? 150 : 255),
            size: 27,
          ),
        ),
      ),
    );
  }
}

class _NoteFilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final Color backgroundColor;
  final Color shadowColor;

  const new({
    required this.child,
    required this.backgroundColor,
    required this.shadowColor,
  });

  @override
  double get minExtent => 92;

  @override
  double get maxExtent => 92;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: backgroundColor,
      elevation: overlapsContent ? 1 : 0,
      shadowColor: shadowColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _NoteFilterHeaderDelegate oldDelegate) {
    return oldDelegate.child != child ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
