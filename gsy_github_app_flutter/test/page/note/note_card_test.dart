import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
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
      2,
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
      22,
    );
  });

  testWidgets('NoteDetailPage removes avatar, author, status and comment bar', (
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
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.byIcon(Icons.ios_share_rounded), findsNothing);
    expect(find.text('你今天又进步了一点点'), findsOneWidget);
    final backCenter = tester.getCenter(
      find.byIcon(Icons.chevron_left_rounded),
    );
    final titleCenter = tester.getCenter(find.text('你今天又进步了一点点'));
    expect((backCenter.dy - titleCenter.dy).abs(), lessThan(0.5));
    expect(
      tester.widget<Text>(find.text('你今天又进步了一点点')).style?.color,
      NoteColors.porcelain,
    );
    expect(find.text('行测'), findsOneWidget);
    expect(find.text('已发布'), findsNothing);
    expect(find.text('说点什么...'), findsNothing);
    expect(find.byType(CircleAvatar), findsNothing);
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

    await tester.pumpWidget(const MaterialApp(home: NoteUploadDialog()));

    expect(find.text('上传笔记'), findsOneWidget);
    expect(find.text('请填写标题后再发布'), findsNothing);
    expect(find.text('申论'), findsOneWidget);

    await tester.tap(find.text('发布'));
    await tester.pump();
    expect(find.text('请填写标题后再发布'), findsOneWidget);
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
