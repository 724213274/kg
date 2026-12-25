import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

class NoteRichTextEditor extends StatefulWidget {
  final QuillController controller;
  final bool enabled;
  final bool fullscreen;
  final bool showHeader;
  final int maxLength;

  const new({
    super.key,
    required this.controller,
    this.enabled = true,
    this.fullscreen = false,
    this.showHeader = true,
    this.maxLength = 5000,
  });

  @override
  State<NoteRichTextEditor> createState() => NoteRichTextEditorState();
}

class NoteRichTextEditorState extends State<NoteRichTextEditor> {
  late final FocusNode _focusNode;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _scrollController = ScrollController();
    widget.controller.readOnly = !widget.enabled;
  }

  @override
  void didUpdateWidget(covariant NoteRichTextEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.controller != widget.controller) {
      widget.controller.readOnly = !widget.enabled;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openFullscreen() async {
    if (!widget.enabled || widget.fullscreen) return;
    await Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: 'note/rich-editor/fullscreen'),
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 210),
        pageBuilder: (routeContext, animation, secondaryAnimation) {
          return _NoteRichTextFullscreenPage(
            sourceController: widget.controller,
            enabled: widget.enabled,
            maxLength: widget.maxLength,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (!mounted || !widget.enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) _focusNode.requestFocus();
    });
  }

  Future<void> openFullscreen() => _openFullscreen();

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final compactToolbarIconTheme = QuillIconTheme(
      iconButtonUnselectedData: IconButtonData(
        color: palette.subtext,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 34, height: 32),
        style: IconButton.styleFrom(
          foregroundColor: palette.subtext,
          minimumSize: const Size(34, 32),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      iconButtonSelectedData: IconButtonData(
        color: palette.text,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 34, height: 32),
        style: IconButton.styleFrom(
          foregroundColor: palette.text,
          backgroundColor: palette.background,
          minimumSize: const Size(34, 32),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
    final compactHeaderStyleDropdownTheme = QuillIconTheme(
      iconButtonUnselectedData: IconButtonData(
        color: palette.subtext,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(height: 32),
        style: IconButton.styleFrom(
          foregroundColor: palette.subtext,
          minimumSize: const Size(0, 32),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
    return Theme(
      data: Theme.of(context).copyWith(
        canvasColor: palette.surface,
        dividerColor: palette.border,
        iconTheme: IconThemeData(color: palette.subtext, size: 20),
        textTheme: Theme.of(context).textTheme
            .apply(bodyColor: palette.text, displayColor: palette.text),
      ),
      child: AnimatedOpacity(
        opacity: widget.enabled ? 1 : 0.64,
        duration: const Duration(milliseconds: 160),
        child: Container(
          constraints: widget.fullscreen ? const BoxConstraints.expand() : null,
          decoration: BoxDecoration(
            color: widget.fullscreen ? palette.surface : palette.background,
            border: Border.all(
              color: widget.fullscreen ? palette.border : Colors.transparent,
            ),
            borderRadius: BorderRadius.circular(widget.fullscreen ? 22 : 13),
            boxShadow: widget.fullscreen
                ? NoteMetrics.softShadow
                : const <BoxShadow>[],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (!widget.fullscreen && widget.showHeader)
                Container(
                  height: 42,
                  padding: const EdgeInsets.only(left: 12, right: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.article_outlined,
                        size: 18,
                        color: palette.subtext,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        '正文编辑',
                        style: NoteTextStyles.meta.copyWith(
                          color: palette.subtext,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: '全屏编辑',
                        onPressed: widget.enabled ? _openFullscreen : null,
                        icon: const Icon(Icons.open_in_full_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
              if (widget.fullscreen)
                IgnorePointer(
                  ignoring: !widget.enabled,
                  child: QuillSimpleToolbar(
                    controller: widget.controller,
                    config: QuillSimpleToolbarConfig(
                      multiRowsDisplay: true,
                      showDividers: true,
                      color: palette.background,
                      sectionDividerColor: palette.border,
                      sectionDividerSpace: 8,
                      toolbarSectionSpacing: 2,
                      toolbarRunSpacing: 2,
                      buttonOptions: QuillSimpleToolbarButtonOptions(
                        base: QuillToolbarBaseButtonOptions(
                          iconSize: 14,
                          iconButtonFactor: 1.35,
                          iconTheme: compactToolbarIconTheme,
                        ),
                        selectHeaderStyleDropdownButton:
                            QuillToolbarSelectHeaderStyleDropdownButtonOptions(
                              iconTheme: compactHeaderStyleDropdownTheme,
                            ),
                      ),
                      showFontFamily: false,
                      showFontSize: false,
                      showBoldButton: true,
                      showItalicButton: true,
                      showUnderLineButton: true,
                      showStrikeThrough: true,
                      showInlineCode: false,
                      showColorButton: false,
                      showBackgroundColorButton: false,
                      showClearFormat: true,
                      showAlignmentButtons: false,
                      showHeaderStyle: true,
                      showListNumbers: true,
                      showListBullets: true,
                      showListCheck: false,
                      showCodeBlock: false,
                      showQuote: true,
                      showIndent: false,
                      showLink: false,
                      showUndo: true,
                      showRedo: true,
                      showDirection: false,
                      showSearchButton: false,
                      showSubscript: false,
                      showSuperscript: false,
                    ),
                  ),
                ),
              Container(height: 1, color: palette.border),
              if (widget.fullscreen)
                Expanded(child: _buildQuillEditor())
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 150),
                  child: _buildQuillEditor(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuillEditor() {
    return QuillEditor.basic(
      controller: widget.controller,
      focusNode: _focusNode,
      scrollController: _scrollController,
      config: QuillEditorConfig(
        scrollable: widget.fullscreen,
        expands: widget.fullscreen,
        autoFocus: widget.fullscreen,
        placeholder: '记录要点、结构和易错点……',
        minHeight: widget.fullscreen ? null : 150,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
        enableInteractiveSelection: widget.enabled,
        enableSelectionToolbar: true,
        customStyles: const DefaultStyles(
          placeHolder: DefaultTextBlockStyle(
            TextStyle(
              // fontSize: 16, // 调小这里，默认通常是 16
              color: Colors.grey, // 可选：调整颜色
            ),
            HorizontalSpacing(0, 0),
            VerticalSpacing(0, 0),
            VerticalSpacing(0, 0),
            null,
          ),
        ),
      ),
    );
  }
}

class _NoteRichTextFullscreenPage extends StatefulWidget {
  final QuillController sourceController;
  final bool enabled;
  final int maxLength;

  const new({
    required this.sourceController,
    required this.enabled,
    this.maxLength = 5000,
  });

  @override
  State<_NoteRichTextFullscreenPage> createState() =>
      _NoteRichTextFullscreenPageState();
}

class _NoteRichTextFullscreenPageState
    extends State<_NoteRichTextFullscreenPage> {
  late final QuillController _controller;
  bool _allowPop = false;
  bool _synced = false;

  @override
  void initState() {
    super.initState();
    final document = Document.fromJson(
      widget.sourceController.document.toDelta().toJson(),
    );
    final maxOffset = document.length > 0 ? document.length - 1 : 0;
    final sourceOffset = widget.sourceController.selection.extentOffset;
    _controller = QuillController(
      document: document,
      selection: TextSelection.collapsed(
        offset: sourceOffset.clamp(0, maxOffset).toInt(),
      ),
      readOnly: !widget.enabled,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncBack() {
    if (_synced) return;
    _synced = true;
    final source = widget.sourceController;
    final selection = _controller.selection;
    source.document = Document.fromJson(
      _controller.document.toDelta().toJson(),
    );
    final maxOffset = source.document.length > 0
        ? source.document.length - 1
        : 0;
    source.updateSelection(
      TextSelection.collapsed(
        offset: selection.extentOffset.clamp(0, maxOffset).toInt(),
      ),
      ChangeSource.local,
    );
  }

  void _requestClose() {
    if (_allowPop) return;
    _syncBack();
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_allowPop) _requestClose();
      },
      child: Scaffold(
        backgroundColor: palette.background,
        resizeToAvoidBottomInset: false,
        body: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Tooltip(
                        message: '恢复原大小',
                        child: GestureDetector(
                          onTap: _requestClose,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: palette.surface.withAlpha(230),
                              ),
                              boxShadow: NoteMetrics.softShadow,
                            ),
                            child: Icon(
                              Icons.close_fullscreen_rounded,
                              color: palette.text,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '正文',
                              style: TextStyle(
                                color: palette.text,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Row(
                              children: [
                                Text(
                                  '全屏编辑',
                                  style: TextStyle(
                                    color: palette.subtext,
                                    fontSize: 11,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    ' · 点击左上角缩小返回',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: palette.subtext,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => Text(
                          '${_controller.document.toPlainText().trim().length}/${widget.maxLength}',
                          style: TextStyle(
                            color: palette.textMuted,
                            fontSize: 11.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: NoteRichTextEditor(
                      controller: _controller,
                      enabled: widget.enabled,
                      fullscreen: true,
                      maxLength: widget.maxLength,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: [
                      Text(
                        '内容草稿自动保存',
                        style: TextStyle(
                          color: palette.textMuted,
                          fontSize: 11.4,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _requestClose,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: NoteColors.primaryGradient,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x474C5BFF),
                                blurRadius: 20,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Text(
                            '完成并缩小',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.8,
                              fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }
}
