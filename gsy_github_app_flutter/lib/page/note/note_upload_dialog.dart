import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note_api.dart';
import 'note_file_picker_stub.dart'
    if (dart.library.html) 'note_file_picker_web.dart';
import 'note_rich_text.dart';
import 'note_rich_text_editor.dart';
import 'note_video_slide.dart';

enum NoteUploadResult { created, updated, authExpired }

class NoteUploadDialog extends StatefulWidget {
  final RenrenNote? initialNote;

  const new({super.key, this.initialNote});

  @override
  NoteUploadDialogState createState() => NoteUploadDialogState();
}

class NoteUploadDialogState extends State<NoteUploadDialog> {
  static const int _maxFileSize = 100 * 1024 * 1024;
  static const int _maxContentLength = 500;
  static const int _maxTitleLength = 40;

  final TextEditingController titleController = TextEditingController();
  final List<RenrenNoteMedia> media = <RenrenNoteMedia>[];
  late final QuillController contentController;
  final GlobalKey<NoteRichTextEditorState> _editorKey =
      GlobalKey<NoteRichTextEditorState>();

  String subject = '行测';
  String? error;
  bool showTitleError = false;
  bool saving = false;
  bool uploading = false;
  bool _autosaving = false;
  bool _autosaveFailed = false;
  bool _closed = false;
  final List<_PendingUpload> _pendingUploads = <_PendingUpload>[];
  DateTime? _lastAutosavedAt;
  String? _draftId;
  String _savedSnapshot = '';
  Timer? _autosaveTimer;

  bool get busy => saving || uploading;
  bool get editing => widget.initialNote != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialNote;
    final delta = noteHtmlToDelta(initial?.content ?? '');
    final document = Document.fromJson(delta.toJson());
    contentController = QuillController(
      document: document,
      selection: TextSelection.collapsed(offset: document.length - 1),
    );
    if (initial != null) {
      titleController.text = initial.title;
      if (initial.subject == '行测' || initial.subject == '申论') {
        subject = initial.subject;
      }
      media.addAll(initial.media);
    }
    _draftId = initial?.id;
    _savedSnapshot = _currentSnapshot();
    titleController.addListener(_onTitleChanged);
    contentController.addListener(_onContentChanged);
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    titleController
      ..removeListener(_onTitleChanged)
      ..dispose();
    contentController
      ..removeListener(_onContentChanged)
      ..dispose();
    super.dispose();
  }

  void _onTitleChanged() {
    if (!mounted) return;
    setState(() {
      if (showTitleError && titleController.text.trim().isNotEmpty) {
        showTitleError = false;
      }
    });
    _scheduleAutosave();
  }

  void _onContentChanged() {
    if (!mounted) return;
    setState(() {});
    _scheduleAutosave();
  }

  String _currentSnapshot() {
    final content = contentController.document.toPlainText().trim();
    final mediaKeys = media.map((item) => '${item.type}:${item.url}').join(',');
    return '${titleController.text.trim()}|$subject|$content|$mediaKeys';
  }

  void _scheduleAutosave() {
    if (_closed) return;
    if (_currentSnapshot() == _savedSnapshot) return;
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 1200), () {
      unawaited(_autosaveDraft());
    });
  }

  bool get _hasAnythingToSave {
    return titleController.text.trim().isNotEmpty ||
        contentController.document.toPlainText().trim().isNotEmpty ||
        media.isNotEmpty;
  }

  Future<void> _autosaveDraft({bool force = false}) async {
    if (_closed || saving) return;
    if (_autosaving) {
      _scheduleAutosave();
      return;
    }
    final snapshot = _currentSnapshot();
    if (!force && (snapshot == _savedSnapshot || !_hasAnythingToSave)) {
      return;
    }
    _autosaving = true;
    if (mounted) {
      setState(() {
        _autosaveFailed = false;
      });
    }
    try {
      final title = titleController.text.trim();
      final draft = RenrenNoteDraft(
        id: _draftId,
        title: title.isEmpty ? '未命名学习笔记' : title,
        subject: subject,
        status: '草稿',
        content: noteDeltaToHtml(contentController.document.toDelta()),
        media: List<RenrenNoteMedia>.unmodifiable(media),
      );
      if (_draftId != null && _draftId!.isNotEmpty) {
        await RenrenNoteApi.update(draft);
      } else {
        final id = await RenrenNoteApi.create(draft);
        if (id.isNotEmpty) _draftId = id;
      }
      _savedSnapshot = snapshot;
      _lastAutosavedAt = DateTime.now();
      if (mounted) {
        setState(() {
          _autosaveFailed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _autosaveFailed = true);
      }
    } finally {
      _autosaving = false;
      if (mounted) setState(() {});
      if (!_closed && _currentSnapshot() != _savedSnapshot) {
        _scheduleAutosave();
      }
    }
  }

  Future<void> _handleBack() async {
    if (busy) return;
    _autosaveTimer?.cancel();
    if (_currentSnapshot() != _savedSnapshot && _hasAnythingToSave) {
      await _autosaveDraft();
    }
    if (!mounted) return;
    _closed = true;
    Navigator.of(context).maybePop();
  }

  bool _isAuthFailure(RenrenApiException exception) {
    final message = exception.message;
    return exception.code == 401 ||
        exception.code == 403 ||
        message.contains('token失效') ||
        message.contains('登录已失效') ||
        message.contains('重新登录') ||
        message.contains('未授权');
  }

  Future<void> _closeWithAuthExpired() async {
    await RenrenApi.clearLocalSession();
    if (!mounted) return;
    Navigator.of(context).pop(NoteUploadResult.authExpired);
  }

  void _setError(Object value, String fallback) {
    if (!mounted) return;
    setState(() {
      error = value is RenrenApiException ? value.message : fallback;
    });
  }

  Future<void> _pickImages() async {
    if (busy) return;
    try {
      await _uploadFiles(await pickNoteImages());
    } catch (error) {
      _setError(error, '图片选择失败');
    }
  }

  Future<void> _pickVideo() async {
    if (busy) return;
    try {
      await _uploadFiles(await pickNoteVideo());
    } catch (error) {
      _setError(error, '视频选择失败');
    }
  }

  Future<void> _uploadFiles(List<PickedNoteFile> files) async {
    if (files.isEmpty) return;
    for (final file in files) {
      if (file.size > _maxFileSize) {
        if (mounted) setState(() => error = '单个素材不能超过 100MB');
        return;
      }
    }

    setState(() {
      uploading = true;
      error = null;
      _pendingUploads
        ..clear()
        ..addAll(files.map((file) => _PendingUpload(file)));
    });
    try {
      for (final pending in List<_PendingUpload>.of(_pendingUploads)) {
        if (mounted) setState(() => pending.uploading = true);
        final item = await RenrenNoteApi.uploadMedia(
          name: pending.file.name,
          type: pending.file.type,
          bytes: pending.file.bytes,
          onSendProgress: (sent, total) {
            if (!mounted || total <= 0) return;
            setState(() {
              pending.progress = (sent / total).clamp(0.0, 1.0);
            });
          },
        );
        if (!mounted) return;
        setState(() {
          _pendingUploads.remove(pending);
          media.add(item);
        });
        _scheduleAutosave();
      }
    } on RenrenApiException catch (exception) {
      if (_isAuthFailure(exception)) {
        await _closeWithAuthExpired();
        return;
      }
      _setError(exception, '文件上传失败');
    } catch (error) {
      _setError(error, '文件上传失败');
    } finally {
      if (mounted) {
        setState(() {
          uploading = false;
          _pendingUploads.clear();
        });
      }
    }
  }

  Future<void> _submit(String status) async {
    final title = titleController.text.trim();
    if (status == '已发布' && title.isEmpty) {
      setState(() => showTitleError = true);
      return;
    }
    final plainContent = contentController.document.toPlainText().trim();
    if (plainContent.length > _maxContentLength) {
      setState(() => error = '正文不能超过 $_maxContentLength 字');
      return;
    }
    if (uploading) return;
    final htmlContent = noteDeltaToHtml(contentController.document.toDelta());

    _autosaveTimer?.cancel();
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final draft = RenrenNoteDraft(
        id: _draftId,
        title: title.isEmpty ? '未命名学习笔记' : title,
        subject: subject,
        status: status,
        content: htmlContent,
        media: List<RenrenNoteMedia>.unmodifiable(media),
      );
      if (_draftId != null && _draftId!.isNotEmpty) {
        await RenrenNoteApi.update(draft);
      } else {
        final id = await RenrenNoteApi.create(draft);
        if (id.isNotEmpty) _draftId = id;
      }
      if (!mounted) return;
      _closed = true;
      Navigator.of(context)
          .pop(editing ? NoteUploadResult.updated : NoteUploadResult.created);
    } on RenrenApiException catch (exception) {
      if (_isAuthFailure(exception)) {
        await _closeWithAuthExpired();
        return;
      }
      _setError(exception, '笔记保存失败');
    } catch (error) {
      _setError(error, '笔记保存失败');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final titleLength = titleController.text.characters.length;
    final contentLength = contentController.document
        .toPlainText()
        .trim()
        .length;
    final statusText = uploading
        ? '素材上传中…'
        : saving
        ? '保存中…'
        : _autosaving
        ? '自动保存中…'
        : _autosaveFailed
        ? '自动保存失败，稍后重试'
        : (_lastAutosavedAt != null || editing)
        ? '草稿已自动保存'
        : '草稿未保存';
    final statusColor = _autosaveFailed ? palette.danger : palette.green;
    return Scaffold(
      backgroundColor: palette.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Row(
                children: [
                  _UploadBackButton(
                    onTap: busy ? null : () => unawaited(_handleBack()),
                  ),
                  const Spacer(),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x2418B477),
                          blurRadius: 0,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    statusText,
                    style: const TextStyle(
                      color: Color(0xFF7E88A3),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 11, 18, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      editing ? '编辑笔记' : '新建笔记',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 25,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '整理要点，留住每一次进步',
                      style: TextStyle(
                        color: Color(0xFF8089A4),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: NoteMetrics.contentMaxWidth,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldCard(
                          palette,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _label('标题'),
                                  const Spacer(),
                                  Text(
                                    '$titleLength/$_maxTitleLength',
                                    style: const TextStyle(
                                      color: Color(0xFFA1A8BC),
                                      fontSize: 10.8,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 46,
                                child: TextField(
                                  controller: titleController,
                                  enabled: !busy,
                                  maxLength: _maxTitleLength,
                                  textInputAction: TextInputAction.next,
                                  style: TextStyle(
                                    color: palette.text,
                                    fontSize: 14.5,
                                  ),
                                  decoration: InputDecoration(
                                    counterText: '',
                                    hintText: '给这篇笔记起个标题',
                                    hintStyle: TextStyle(
                                      color: palette.textMuted,
                                      fontSize: 14.5,
                                    ),
                                    filled: true,
                                    fillColor: palette.background,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 13,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(13),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(13),
                                      borderSide: BorderSide(
                                        color: showTitleError
                                            ? palette.danger.withAlpha(180)
                                            : Colors.transparent,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(13),
                                      borderSide: BorderSide(
                                        color: palette.primary.withAlpha(130),
                                      ),
                                    ),
                                    disabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(13),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              if (showTitleError) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: palette.danger,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '请填写标题后再发布',
                                      style: TextStyle(
                                        color: palette.danger,
                                        fontSize: 11.2,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _fieldCard(
                          palette,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('科目'),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(child: _subjectPick(palette, '行测')),
                                  const SizedBox(width: 10),
                                  Expanded(child: _subjectPick(palette, '申论')),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _fieldCard(
                          palette,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _label('正文'),
                                  const Spacer(),
                                  Text(
                                    '$contentLength/$_maxContentLength',
                                    style: const TextStyle(
                                      color: Color(0xFFA1A8BC),
                                      fontSize: 10.8,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Tooltip(
                                    message: '全屏编辑',
                                    child: InkWell(
                                      onTap: busy
                                          ? null
                                          : () => _editorKey.currentState
                                                ?.openFullscreen(),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        width: 26,
                                        height: 26,
                                        decoration: BoxDecoration(
                                          color: palette.primarySoft,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.open_in_full_rounded,
                                          size: 14,
                                          color: palette.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              NoteRichTextEditor(
                                key: _editorKey,
                                controller: contentController,
                                enabled: !busy,
                                showHeader: false,
                                maxLength: _maxContentLength,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _fieldCard(
                          palette,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('附件'),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _attachButton(
                                      palette,
                                      icon: Icons.image_outlined,
                                      label: '添加图片',
                                      background: palette.primarySoft,
                                      foreground: palette.primary,
                                      onTap: busy ? null : _pickImages,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _attachButton(
                                      palette,
                                      icon: Icons.videocam_outlined,
                                      label: '添加视频',
                                      background: palette.accentSoft,
                                      foreground: const Color(0xFFF07438),
                                      onTap: busy ? null : _pickVideo,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Icon(
                                      Icons.info_outline_rounded,
                                      size: 13,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '支持 JPG、PNG、MP4 格式，单个文件不超过 100MB',
                                      style: TextStyle(
                                        color: palette.textMuted,
                                        fontSize: 11.1,
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_pendingUploads.isNotEmpty ||
                                  media.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.start,
                                  children: [
                                    for (final item in media)
                                      _mediaThumb(
                                        palette,
                                        item,
                                        onRemove: busy
                                            ? null
                                            : () {
                                                setState(
                                                  () => media.remove(item),
                                                );
                                                _scheduleAutosave();
                                              },
                                        onPreview: () =>
                                            _previewUploadedMedia(item),
                                      ),
                                    for (final pending in _pendingUploads)
                                      _pendingUploadThumb(palette, pending),
                                  ],
                                ),
                              ],
                              if (error != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  error!,
                                  style: TextStyle(
                                    color: palette.danger,
                                    fontSize: 12.3,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ColoredBox(
        color: palette.background,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: NoteMetrics.contentMaxWidth,
                ),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: palette.surface.withAlpha(242),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: NoteMetrics.dockShadow,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 56,
                        height: 46,
                        child: Material(
                          color: palette.soft,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: busy
                                ? null
                                : () => Navigator.of(context).pop(),
                            child: const Center(
                              child: Text(
                                '取消',
                                style: TextStyle(
                                  color: Color(0xFF68718C),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _footerButton(
                          label: editing ? '更新草稿' : '草稿',
                          foreground: const Color(0xFF4352E8),
                          gradient: null,
                          background: palette.primarySoft,
                          onTap: busy ? null : () => _submit('草稿'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _footerButton(
                          label: saving
                              ? (editing ? '更新中' : '发布中')
                              : (editing ? '更新发布' : '发布'),
                          foreground: Colors.white,
                          gradient: NoteColors.primaryGradient,
                          background: null,
                          onTap: busy ? null : () => _submit('已发布'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldCard(NoteThemeData palette, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: NoteMetrics.softShadow,
      ),
      child: child,
    );
  }

  Widget _label(String text) {
    final palette = context.noteTheme;
    return Text(
      text,
      style: TextStyle(
        color: palette.text,
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _subjectPick(NoteThemeData palette, String value) {
    final selected = subject == value;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: busy
          ? null
          : () {
              setState(() => subject = value);
              _scheduleAutosave();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft : palette.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? palette.accent.withAlpha(97) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                color: selected ? const Color(0xFFCE5F22) : palette.subtext,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.check_rounded,
                size: 16,
                color: Color(0xFFCE5F22),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _attachButton(
    NoteThemeData palette, {
    required IconData icon,
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: palette.background,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 17, color: foreground),
              ),
              const SizedBox(width: 9),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF39435F),
                  fontSize: 12.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _previewUploadedMedia(RenrenNoteMedia item) {
    if (item.url.trim().isEmpty) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => _UploadMediaPreviewPage(item: item),
      ),
    );
  }

  void _previewLocalFile(PickedNoteFile file) {
    if (file.type != 'image') return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            _LocalImagePreviewPage(name: file.name, bytes: file.bytes),
      ),
    );
  }

  Widget _mediaThumb(
    NoteThemeData palette,
    RenrenNoteMedia item, {
    required VoidCallback? onRemove,
    required VoidCallback onPreview,
  }) {
    final isVideo = item.type == 'video';
    return SizedBox(
      width: 84,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPreview,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 84,
                    height: 84,
                    child: isVideo
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              if (item.poster.trim().isNotEmpty)
                                Image.network(
                                  item.poster,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: NoteColors.heroGradient,
                                    ),
                                  ),
                                )
                              else
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: NoteColors.heroGradient,
                                  ),
                                ),
                              const Center(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      color: NoteColors.primary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Image.network(
                            item.url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => ColoredBox(
                              color: palette.primarySoft,
                              child: Icon(
                                Icons.image_outlined,
                                color: palette.primary,
                                size: 26,
                              ),
                            ),
                          ),
                  ),
                ),
                Positioned(
                  right: 3,
                  top: 3,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Color(0xB30F1630),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: palette.subtext, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _pendingUploadThumb(NoteThemeData palette, _PendingUpload pending) {
    final isVideo = pending.file.type == 'video';
    final percent = (pending.progress * 100).round();
    final canPreview = !isVideo;
    return SizedBox(
      width: 84,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canPreview ? () => _previewLocalFile(pending.file) : null,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (isVideo)
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: NoteColors.heroGradient,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.videocam_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      )
                    else
                      Image.memory(
                        pending.file.bytes,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: palette.primarySoft,
                          child: Icon(
                            Icons.image_outlined,
                            color: palette.primary,
                            size: 26,
                          ),
                        ),
                      ),
                    if (pending.uploading)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x990F1630),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '$percent%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pending.progress,
              minHeight: 5,
              backgroundColor: palette.border,
              color: palette.primary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            pending.file.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: palette.subtext, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _footerButton({
    required String label,
    required Color foreground,
    required Gradient? gradient,
    required Color? background,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          gradient: gradient,
          borderRadius: BorderRadius.circular(15),
          boxShadow: gradient == null
              ? null
              : const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x4D4C5BFF),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _UploadBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const new({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(14),
      shadowColor: const Color(0x14273859),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: palette.text,
          ),
        ),
      ),
    );
  }
}

class _PendingUpload {
  final PickedNoteFile file;
  double progress = 0;
  bool uploading = false;

  new(this.file);
}

class _UploadMediaPreviewPage extends StatelessWidget {
  final RenrenNoteMedia item;

  const new({required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (item.type == 'video')
            NoteVideoSlide(url: item.url)
          else
            InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(
                child: Image.network(
                  item.url,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 56,
                    ),
                  ),
                ),
              ),
            ),
          const Positioned(left: 12, top: 8, child: _PreviewCloseButton()),
        ],
      ),
    );
  }
}

class _LocalImagePreviewPage extends StatelessWidget {
  final String name;
  final Uint8List bytes;

  const new({required this.name, required this.bytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Center(
              child: Image.memory(
                bytes,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 56,
                  ),
                ),
              ),
            ),
          ),
          const Positioned(left: 12, top: 8, child: _PreviewCloseButton()),
        ],
      ),
    );
  }
}

class _PreviewCloseButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Material(
        color: Colors.white.withAlpha(28),
        shape: const CircleBorder(side: BorderSide(color: Color(0x38FFFFFF))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).maybePop(),
          child: const SizedBox(
            width: 40,
            height: 40,
            child: Icon(Icons.close_rounded, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}
