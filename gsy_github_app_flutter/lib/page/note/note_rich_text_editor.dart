import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note_design.dart';

class NoteRichTextEditor extends StatefulWidget {
  final QuillController controller;
  final bool enabled;
  final bool fullscreen;

  const new({
    super.key,
    required this.controller,
    this.enabled = true,
    this.fullscreen = false,
  });

  @override
  State<NoteRichTextEditor> createState() => _NoteRichTextEditorState();
}

class _NoteRichTextEditorState extends State<NoteRichTextEditor> {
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
            color: palette.surface,
            border: Border.all(color: palette.border),
            borderRadius: BorderRadius.circular(NoteMetrics.controlRadius),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (!widget.fullscreen)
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
                        '富文本正文',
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
                  constraints: const BoxConstraints(minHeight: 260),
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
        minHeight: widget.fullscreen ? null : 260,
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

  const new({required this.sourceController, required this.enabled});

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
          child: Column(
            children: [
              NoteChromeBar(
                title: '全屏编辑',
                onBack: _requestClose,
                trailing: IconButton(
                  tooltip: '恢复原大小',
                  onPressed: _requestClose,
                  icon: const Icon(
                    Icons.close_fullscreen_rounded,
                    color: NoteColors.porcelain,
                    size: 24,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: NoteRichTextEditor(
                    controller: _controller,
                    enabled: widget.enabled,
                    fullscreen: true,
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
