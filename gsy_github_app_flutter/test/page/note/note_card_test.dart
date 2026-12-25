import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/note/note_api.dart';
import 'package:gsy_github_app_flutter/page/note/note_card.dart';
import 'package:gsy_github_app_flutter/page/note/note_content_utils.dart';
import 'package:gsy_github_app_flutter/page/note/note_design.dart';
import 'package:gsy_github_app_flutter/page/note/note_detail_page.dart';
import 'package:gsy_github_app_flutter/page/note/note_media_carousel.dart';
import 'package:gsy_github_app_flutter/page/note/note_upload_dialog.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/page/my_page_widgets.dart';

void main() {
  test('plainNoteText strips HTML and normalizes whitespace', () {
    expect(plainNoteText('<p>第一段</p><p>第二段</p>'), '第一段第二段');
    expect(noteParagraphs('<p>第一段</p><p>第二段</p>'), <String>['第一段', '第二段']);
    expect(noteParagraphs('第一段\n第二段'), <String>['第一段', '第二段']);
    expect(noteParagraphs('第一段<br>第二段'), <String>['第一段', '第二段']);
  });

  test('note model parses favorite state and video metadata', () {
    final note = RenrenNote.fromJson(<String, dynamic>{
      'id': '1',
      'title': '视频笔记',
      'subject': '申论',
      'status': '已发布',
      'type': '图文',
      'cover': '',
      'summary': '',
      'content': '',
      'creatorName': 'admin',
      'creatorNameID': 1,
      'favorited': true,
      'favoriteCount': 3,
      'favoriteTime': '2025-05-10T21:36:00',
      'media': <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'video',
          'name': 'demo.mp4',
          'url': 'https://example.com/demo.mp4',
          'poster': 'https://example.com/demo.jpg',
          'duration': 42.5,
        },
      ],
    });
    expect(note.favorited, isTrue);
    expect(note.favoriteCount, 3);
    expect(note.favoriteTime, '2025-05-10T21:36:00');
    expect(note.favoriteDisplayDate, '2025年5月10日');
    expect(note.media.single.poster, 'https://example.com/demo.jpg');
    expect(note.media.single.duration, 42.5);
  });

  test('profile model parses study stats and weekly checkins', () {
    final profile = RenrenNoteProfile.fromJson(<String, dynamic>{
      'userId': '1',
      'username': 'admin',
      'nickname': '管理员',
      'headUrl': '',
      'joinedDays': '16',
      'total': '9',
      'published': '8',
      'draft': '1',
      'favoriteCount': '2',
      'streakDays': '3',
      'weeklyActiveDays': '2',
      'weeklyCheckins': <bool>[true, false, true, false, false, false, false],
    });
    expect(profile.total, 9);
    expect(profile.streakDays, 3);
    expect(profile.weeklyCheckins.where((item) => item).length, 2);
  });

  test('note display date uses prototype-friendly relative labels', () {
    final now = DateTime.now();
    final today = RenrenNote(
      id: 'today',
      title: '',
      subject: '',
      status: '',
      type: '',
      cover: '',
      summary: '',
      content: '',
      media: const [],
      creatorName: '',
      creatorNameID: null,
      updateDate:
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} 08:06:00',
    );
    final yesterday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 1));
    final previous = RenrenNote(
      id: 'yesterday',
      title: '',
      subject: '',
      status: '',
      type: '',
      cover: '',
      summary: '',
      content: '',
      media: const [],
      creatorName: '',
      creatorNameID: null,
      updateDate:
          '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')} 20:00:00',
    );

    expect(today.displayDate, '今天 08:06');
    expect(previous.displayDate, '昨天');
  });

  testWidgets('NoteCard renders title, status and summary', (tester) async {
    const note = RenrenNote(
      id: '1',
      title: '行测错题整理',
      subject: '行测',
      status: '已发布',
      type: '图文',
      cover: '',
      summary: '判断推理重点复盘',
      content: '<p>判断推理重点复盘</p>',
      media: [],
      creatorName: 'admin',
      creatorNameID: 1067246875800000001,
      updateDate: '2026-12-12 10:00:00',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: NoteCard(note: note, summary: '判断推理重点复盘'),
          ),
        ),
      ),
    );

    expect(find.text('行测错题整理'), findsOneWidget);
    expect(find.text('行测'), findsOneWidget);
    expect(find.text('已发布'), findsOneWidget);
    expect(find.byType(NoteStatusLabel), findsOneWidget);
    expect(find.textContaining('进步笔记'), findsNothing);
    expect(find.text('判断推理重点复盘'), findsOneWidget);
    expect(tester.widget<Text>(find.text('判断推理重点复盘')).maxLines, 2);
    expect(find.byType(CircleAvatar), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('subject badge text is centered inside its outline', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: NoteSubjectBadge(subject: '行测')),
        ),
      ),
    );

    final badgeCenter = tester.getCenter(find.byType(NoteSubjectBadge));
    final textCenter = tester.getCenter(find.text('行测'));
    expect((badgeCenter.dx - textCenter.dx).abs(), lessThan(0.5));
    expect((badgeCenter.dy - textCenter.dy).abs(), lessThan(0.5));
  });

  testWidgets('preference capsule places its thumb by enabled state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NotePreferenceSwitch(value: false, onChanged: (_) {}),
          ),
        ),
      ),
    );
    expect(
      tester.widget<AnimatedPositioned>(find.byType(AnimatedPositioned)).left,
      2.5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NotePreferenceSwitch(value: true, onChanged: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedPositioned>(find.byType(AnimatedPositioned)).left,
      21.5,
    );
  });

  testWidgets('NoteDetailPage uses the new v11 light detail layout', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(600, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const note = RenrenNote(
      id: '1',
      title: '行测错题整理',
      subject: '行测',
      status: '已发布',
      type: '图文',
      cover: '',
      summary: '判断推理重点复盘',
      content: '<p>判断推理重点复盘</p>',
      media: [],
      creatorName: 'admin',
      creatorNameID: 1067246875800000001,
      updateDate: '2026-12-12 10:00:00',
    );

    await tester.pumpWidget(
      const MaterialApp(home: NoteDetailContent(note: note)),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('返回'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
    expect(find.byIcon(Icons.ios_share_rounded), findsNothing);
    expect(find.text('笔记详情'), findsOneWidget);
    final backCenter = tester.getCenter(
      find.byIcon(Icons.arrow_back_ios_new_rounded),
    );
    final titleCenter = tester.getCenter(find.text('笔记详情'));
    expect((backCenter.dy - titleCenter.dy).abs(), lessThan(0.5));
    expect(tester.widget<Text>(find.text('笔记详情')).style?.color, NoteColors.ink);
    expect(find.text('行测'), findsOneWidget);
    expect(find.text('已发布'), findsOneWidget);
    expect(find.text('说点什么...'), findsNothing);
    expect(find.byType(CircleAvatar), findsNothing);
    expect(find.byType(NoteMediaCarousel), findsNothing);
    expect(find.byIcon(Icons.photo_library_outlined), findsNothing);
    final titleTop = tester.getTopLeft(find.text('行测错题整理')).dy;
    expect(tester.getTopLeft(find.text('行测')).dy, lessThan(titleTop));
    expect(
      tester.getTopLeft(find.text(note.displayDate)).dy,
      lessThan(titleTop),
    );
  });

  testWidgets('NoteUploadDialog starts empty and validates only on publish', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates:
            FlutterQuillLocalizations.localizationsDelegates,
        home: NoteUploadDialog(),
      ),
    );

    expect(find.text('新建笔记'), findsOneWidget);
    expect(find.text('请填写标题后再发布'), findsNothing);
    expect(find.text('申论'), findsOneWidget);

    await tester.tap(find.text('发布'));
    await tester.pump();
    expect(find.text('请填写标题后再发布'), findsOneWidget);
  });

  testWidgets('NoteUploadDialog rich editor accepts keyboard input', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates:
            FlutterQuillLocalizations.localizationsDelegates,
        home: NoteUploadDialog(),
      ),
    );
    await tester.pumpAndSettle();

    final rawEditor = tester.state<QuillRawEditorState>(
      find.byType(QuillRawEditor),
    );
    rawEditor.requestKeyboard();
    await tester.pumpAndSettle();
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '富文本输入测试\n',
        selection: TextSelection.collapsed(offset: 7),
      ),
    );
    await tester.pump();

    final state = tester.state<NoteUploadDialogState>(
      find.byType(NoteUploadDialog),
    );
    expect(state.contentController.document.toPlainText(), contains('富文本输入测试'));
    expect(rawEditor.widget.config.focusNode.hasFocus, isTrue);
  });

  testWidgets('富文本可全屏编辑并恢复原大小，内容保持不变', (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(() => tester.view.resetViewInsets());
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates:
            FlutterQuillLocalizations.localizationsDelegates,
        home: NoteUploadDialog(),
      ),
    );
    await tester.pumpAndSettle();

    final state = tester.state<NoteUploadDialogState>(
      find.byType(NoteUploadDialog),
    );
    state.contentController.replaceText(
      0,
      0,
      '全屏编辑内容',
      const TextSelection.collapsed(offset: 6),
    );
    await tester.pump();
    final normalHeight = tester.getSize(find.byType(QuillEditor)).height;

    await tester.tap(find.byTooltip('全屏编辑'));
    await tester.pumpAndSettle();

    expect(find.text('全屏编辑'), findsOneWidget);
    expect(find.byTooltip('恢复原大小'), findsOneWidget);
    expect(
      tester.getSize(find.byType(QuillEditor)).height,
      greaterThan(normalHeight),
    );
    final fullscreenHeight = tester.getSize(find.byType(QuillEditor)).height;

    tester.view.viewInsets = const FakeViewPadding(bottom: 360);
    await tester.pump();
    expect(
      tester.getSize(find.byType(QuillEditor)).height,
      fullscreenHeight,
      reason: '全屏富文本不能因为键盘弹出而压缩高度',
    );
    tester.view.resetViewInsets();
    await tester.pump();

    final fullscreenEditor = tester.state<QuillRawEditorState>(
      find.byType(QuillRawEditor),
    );
    fullscreenEditor.requestKeyboard();
    await tester.pumpAndSettle();
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '全屏编辑内容新增\n',
        selection: TextSelection.collapsed(offset: 8),
      ),
    );
    await tester.pump();
    expect(fullscreenEditor.widget.config.focusNode.hasFocus, isTrue);

    await tester.tap(find.byTooltip('恢复原大小'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('全屏编辑'), findsOneWidget);
    expect(find.byTooltip('恢复原大小'), findsNothing);
    expect(
      state.contentController.document.toPlainText(),
      contains('全屏编辑内容新增'),
    );
  });

  testWidgets('正文紧凑模式隐藏工具栏，全屏编辑时工具栏尺寸紧凑', (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates:
            FlutterQuillLocalizations.localizationsDelegates,
        home: NoteUploadDialog(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(QuillSimpleToolbar), findsNothing);

    await tester.tap(find.byTooltip('全屏编辑'));
    await tester.pumpAndSettle();

    expect(find.byType(QuillSimpleToolbar), findsOneWidget);

    final boldIcon = tester.widget<Icon>(find.byIcon(Icons.format_bold));
    expect(boldIcon.size, closeTo(14 * 1.35, 0.01));

    final boldButton = find
        .ancestor(
          of: find.byIcon(Icons.format_bold),
          matching: find.byType(IconButton),
        )
        .first;
    expect(tester.getSize(boldButton), const Size(34, 32));
  });

  testWidgets('NoteUploadDialog supports editing with prefilled fields', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const note = RenrenNote(
      id: '123',
      title: '草稿标题',
      subject: '行测',
      status: '草稿',
      type: '图文',
      cover: '',
      summary: '草稿摘要',
      content: '待继续编辑的正文',
      media: [
        RenrenNoteMedia(
          type: 'image',
          name: 'draft.png',
          url: 'https://example.com/draft.png',
        ),
      ],
      creatorName: 'admin',
      creatorNameID: 1,
    );

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates:
            FlutterQuillLocalizations.localizationsDelegates,
        home: NoteUploadDialog(initialNote: note),
      ),
    );
    await tester.pump();

    expect(find.text('编辑笔记'), findsOneWidget);
    expect(find.text('更新草稿'), findsOneWidget);
    expect(find.text('更新发布'), findsOneWidget);
    final state = tester.state<NoteUploadDialogState>(
      find.byType(NoteUploadDialog),
    );
    expect(state.titleController.text, '草稿标题');
    expect(state.contentController.document.toPlainText().trim(), '待继续编辑的正文');
    expect(find.text('draft.png'), findsOneWidget);
  });

  testWidgets('NoteMediaCarousel uses half-height 8:5 layout', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const media = [
      RenrenNoteMedia(type: 'image', name: 'one.png', url: 'https://x/1.png'),
      RenrenNoteMedia(type: 'image', name: 'two.png', url: 'https://x/2.png'),
    ];

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: NoteMediaCarousel(media: media)),
      ),
    );

    expect(
      tester.getSize(find.byType(PageView)).height,
      closeTo(600 / (8 / 5), 0.1),
    );
    final pageView = tester.widget<PageView>(find.byType(PageView));
    expect(pageView.controller?.page, 0);
    await tester.tap(find.byKey(const ValueKey<String>('note-media-dot-1')));
    await tester.pumpAndSettle();
    expect(pageView.controller?.page, 1);
    await tester.drag(
      find.byType(PageView),
      const Offset(500, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(pageView.controller?.page, 0);
    await tester.tap(
      find.byKey(const ValueKey<String>('note-image-https://x/1.png')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });
}
