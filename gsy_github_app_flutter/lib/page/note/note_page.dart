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
  static const String _addNoteFabAsset =
      'static/images/note_add_pine_stack.png';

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
  String? _openSwipeNoteId;
  Timer? _searchDebounce;

  bool get _hasMore => _notes.length < _total;
  bool get _lockListScroll => _notes.length <= 2;

  int get _weeklyActiveDays {
    if (_notes.isEmpty) return 0;
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final end = start.add(const Duration(days: 7));
    final dates = _notes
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
    final open = !_searchOpen;
    if (open) {
      // 只展开搜索栏，不主动抢焦点；用户点击输入框后再弹出键盘。
      setState(() => _searchOpen = true);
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
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      final keyword = value.trim();
      if (!mounted || keyword == _keyword) return;
      setState(() => _keyword = keyword);
      _load(refresh: true);
    });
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

  void _removeDeletedNote(RenrenNote note) {
    if (!mounted) return;
    setState(() {
      _notes.removeWhere((item) => item.id == note.id);
      if (_total > 0) _total -= 1;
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
        ),
      );
  }

  void _openNoteDetail(RenrenNote note) {
    final detail = NoteDetailPage(noteId: note.id);
    unawaited(_openNotePage<void>(detail, 'note/${note.id}'));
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
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 210),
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
    return NoteSwipeActionTile(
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
      child: NoteCard(note: note, summary: summary, featured: featured),
    );
  }

  Widget _buildState(BuildContext context) {
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.only(top: 96),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: context.noteTheme.coral,
            ),
          ),
        ),
      );
    }
    if (_error != null) {
      return NoteEmptyState(
        title: '笔记加载失败',
        // message: _error!,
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
          style: TextButton.styleFrom(foregroundColor: palette.text),
          child: const Text('加载失败，点击重试'),
        ),
      ),
    );
  }

  Widget _buildSearchPanel() {
    final palette = context.noteTheme;
    return IgnorePointer(
      ignoring: !_searchOpen,
      child: ExcludeSemantics(
        excluding: !_searchOpen,
        child: ExcludeFocus(
          excluding: !_searchOpen,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            offset: _searchOpen ? Offset.zero : const Offset(0, -1),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 140),
              opacity: _searchOpen ? 1 : 0,
              child: Container(
                key: const ValueKey<String>('note-search-panel'),
                height: 58,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                decoration: BoxDecoration(
                  color: palette.header,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withAlpha(24),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          autofocus: false,
                          onChanged: _onSearchChanged,
                          textInputAction: TextInputAction.search,
                          style: TextStyle(color: palette.text, fontSize: 15),
                          decoration: InputDecoration(
                            hintText: '搜索标题或正文',
                            hintStyle: NoteTextStyles.summary.copyWith(
                              color: palette.subtext,
                              fontSize: 15,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 19,
                              color: palette.subtext,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 38,
                              minHeight: 38,
                            ),
                            filled: true,
                            fillColor: palette.surface,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                NoteMetrics.controlRadius,
                              ),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                NoteMetrics.controlRadius,
                              ),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                NoteMetrics.controlRadius,
                              ),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: toggleSearch,
                      style: TextButton.styleFrom(
                        foregroundColor: NoteColors.porcelain,
                        minimumSize: const Size(42, 42),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('取消'),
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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final palette = context.noteTheme;
    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          NoteRefreshSurface(
            lockScroll: _lockListScroll,
            controller: scrollController,
            color: palette.coral,
            backgroundColor: palette.surface,
            onRefresh: () => _load(refresh: true),
            onNotification: _onScrollNotification,
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: NoteWeeklySummary(
                  total: _total,
                  activeDays: _weeklyActiveDays,
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _NoteFilterHeaderDelegate(
                  backgroundColor: palette.background,
                  shadowColor: palette.border.withAlpha(80),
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
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    // _lockListScroll ? 72 : 96,
                    0,
                  ),
                  sliver: SliverList.builder(
                    itemCount: _notes.length + (_error == null ? 0 : 1),
                    itemBuilder: (context, index) {
                      if (index >= _notes.length) {
                        return _buildLoadMoreError();
                      }
                      return _renderNoteItem(
                        context,
                        _notes[index],
                        featured: _notes.length != 2 && index == 0,
                      );
                    },
                  ),
                ),
            ],
          ),
          Positioned(top: 0, left: 0, right: 0, child: _buildSearchPanel()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loading ? null : _showUploadPage,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.transparent,
        splashColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        elevation: 6,
        highlightElevation: 10,
        disabledElevation: 6,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          _addNoteFabAsset,
          width: 70,
          height: 70,
          fit: BoxFit.cover,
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
  double get minExtent => 89;

  @override
  double get maxExtent => 89;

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
