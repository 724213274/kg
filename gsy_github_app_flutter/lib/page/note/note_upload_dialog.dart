import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note_api.dart';
import 'note_design.dart';
import 'note_file_picker_stub.dart'
    if (dart.library.html) 'note_file_picker_web.dart';
import 'note_rich_text.dart';
import 'note_rich_text_editor.dart';

enum NoteUploadResult { created, updated, authExpired }

class NoteUploadDialog extends StatefulWidget {
  final RenrenNote? initialNote;

  const new({super.key, this.initialNote});

  @override
  NoteUploadDialogState createState() => NoteUploadDialogState();
}

class NoteUploadDialogState extends State<NoteUploadDialog> {
  static const int _maxFileSize = 100 * 1024 * 1024;
  static const int _maxContentLength = 5000;

  final TextEditingController titleController = TextEditingController();
  final List<RenrenNoteMedia> media = <RenrenNoteMedia>[];
  late final QuillController contentController;

  String subject = '申论';
  String? error;
  bool showTitleError = false;
  bool saving = false;
  bool uploading = false;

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
    titleController.addListener(_onTitleChanged);
    contentController.addListener(_onContentChanged);
  }

  @override
  void dispose() {
    titleController
      ..removeListener(_onTitleChanged)
      ..dispose();
    contentController
      ..removeListener(_onContentChanged)
      ..dispose();
    super.dispose();
  }

  void _onTitleChanged() {
    if (!showTitleError || titleController.text.trim().isEmpty) return;
    setState(() => showTitleError = false);
  }

  void _onContentChanged() {
    if (mounted) setState(() {});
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
    });
    try {
      for (final file in files) {
        final item = await RenrenNoteApi.uploadMedia(
          name: file.name,
          type: file.type,
          bytes: file.bytes,
        );
        if (!mounted) return;
        setState(() => media.add(item));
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
      if (mounted) setState(() => uploading = false);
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

    setState(() {
      saving = true;
      error = null;
    });
    try {
      final draft = RenrenNoteDraft(
        id: widget.initialNote?.id,
        title: title.isEmpty ? '未命名学习笔记' : title,
        subject: subject,
        status: status,
        content: htmlContent,
        media: List<RenrenNoteMedia>.unmodifiable(media),
      );
      if (editing) {
        await RenrenNoteApi.update(draft);
      } else {
        await RenrenNoteApi.create(draft);
      }
      if (!mounted) return;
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
    return Scaffold(
      backgroundColor: palette.background,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          NoteChromeBar(
            title: editing ? '编辑笔记' : '上传笔记',
            onBack: busy ? null : () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 112),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('标题'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleController,
                    enabled: !busy,
                    maxLength: 80,
                    style: TextStyle(color: palette.text, fontSize: 16),
                    decoration:
                        _inputDecoration(
                          hint: '给这篇笔记起个标题',
                          invalid: showTitleError,
                        ).copyWith(
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 12,
                          ), // 加这里
                        ),
                  ),
                  if (showTitleError)
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Row(
                        children: [
                          _ErrorDot(),
                          SizedBox(width: 8),
                          Text(
                            '请填写标题后再发布',
                            style: TextStyle(
                              color: palette.coral,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 22),
                  _label('科目'),
                  const SizedBox(height: 4),
                  Container(
                    height: 45,
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: palette.border)),
                    ),
                    child: Row(
                      children: [
                        _subjectTab('行测'),
                        const SizedBox(width: 24),
                        _subjectTab('申论'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _label('正文'),
                      const Spacer(),
                      Text(
                        '${contentController.document.toPlainText().trim().length}/$_maxContentLength',
                        style: NoteTextStyles.meta.copyWith(
                          color: palette.subtext,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  NoteRichTextEditor(
                    controller: contentController,
                    enabled: !busy,
                  ),
                  const SizedBox(height: 14),
                  _label('附件'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _attachButton(
                          icon: Icons.image_outlined,
                          label: '添加图片',
                          onTap: busy ? null : _pickImages,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _attachButton(
                          icon: Icons.videocam_outlined,
                          label: '添加视频',
                          onTap: busy ? null : _pickVideo,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    uploading ? '素材上传中…' : '支持 JPG、PNG、MP4 格式，单个文件不超过 100MB',
                    style: NoteTextStyles.meta.copyWith(
                      color: palette.subtext,
                      fontSize: 13,
                    ),
                  ),
                  if (media.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: media
                          .map(
                            (item) => _mediaChip(
                              item,
                              onRemove: busy
                                  ? null
                                  : () => setState(() => media.remove(item)),
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      error!,
                      style: TextStyle(color: palette.coral, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              TextButton(
                onPressed: busy ? null : () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: palette.text,
                  minimumSize: const Size(52, 48),
                ),
                child: const Text(
                  '取消',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _footerOutline(
                  editing ? '更新草稿' : '草稿',
                  () => _submit('草稿'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _footerPrimary(
                  editing ? '更新发布' : '发布',
                  () => _submit('已发布'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    final palette = context.noteTheme;
    return Text(
      text,
      style: TextStyle(
        color: palette.text,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    bool invalid = false,
  }) {
    final palette = context.noteTheme;
    return InputDecoration(
      hintText: hint,
      hintStyle: NoteTextStyles.summary.copyWith(
        color: palette.subtext,
        fontSize: 16,
      ),
      filled: true,
      fillColor: palette.surface,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NoteMetrics.controlRadius),
        borderSide: BorderSide(color: invalid ? palette.coral : palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NoteMetrics.controlRadius),
        borderSide: BorderSide(color: invalid ? palette.coral : palette.text),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NoteMetrics.controlRadius),
        borderSide: BorderSide(color: palette.border),
      ),
    );
  }

  Widget _subjectTab(String value) {
    final palette = context.noteTheme;
    final selected = subject == value;
    return InkWell(
      onTap: busy ? null : () => setState(() => subject = value),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      child: Container(
        height: 45,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: selected
              ? Border(bottom: BorderSide(color: palette.text, width: 2))
              : null,
        ),
        child: Text(
          value,
          style: TextStyle(
            color: selected ? palette.text : palette.subtext,
            fontSize: 15,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _attachButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    final palette = context.noteTheme;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.text,
        minimumSize: const Size.fromHeight(48),
        side: BorderSide(color: palette.text),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NoteMetrics.controlRadius),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _mediaChip(RenrenNoteMedia item, {required VoidCallback? onRemove}) {
    final palette = context.noteTheme;
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      height: 30,
      padding: const EdgeInsets.only(left: 10, right: 4),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            item.type == 'video'
                ? Icons.videocam_outlined
                : Icons.image_outlined,
            size: 15,
            color: palette.subtext,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NoteTextStyles.meta.copyWith(color: palette.subtext),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: '移除',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 24, height: 24),
            icon: const Icon(Icons.close_rounded, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _footerOutline(String label, VoidCallback onTap) {
    final palette = context.noteTheme;
    return OutlinedButton(
      onPressed: busy ? null : onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.text,
        minimumSize: const Size.fromHeight(48),
        side: BorderSide(color: palette.text),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NoteMetrics.controlRadius),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: Text(saving ? (editing ? '更新中' : '保存中') : label),
    );
  }

  Widget _footerPrimary(String label, VoidCallback onTap) {
    final palette = context.noteTheme;
    return FilledButton(
      onPressed: busy ? null : onTap,
      style: FilledButton.styleFrom(
        backgroundColor: palette.coral,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NoteMetrics.controlRadius),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: Text(saving ? (editing ? '更新中' : '发布中') : label),
    );
  }
}

class _ErrorDot extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: palette.coral, shape: BoxShape.circle),
    );
  }
}
