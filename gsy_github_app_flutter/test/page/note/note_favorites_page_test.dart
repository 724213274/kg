import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/note/note_api.dart';
import 'package:gsy_github_app_flutter/page/note/note_favorites_page.dart';

RenrenNote _note({
  required String id,
  required String title,
  required String subject,
  required String favoriteTime,
}) {
  return RenrenNote(
    id: id,
    title: title,
    subject: subject,
    status: '已发布',
    type: '图文',
    cover: '',
    summary: '$title 摘要',
    content: '<p>$title 正文</p>',
    media: const <RenrenNoteMedia>[],
    creatorName: 'admin',
    creatorNameID: 1,
    favorited: true,
    favoriteCount: 1,
    favoriteTime: favoriteTime,
  );
}

void main() {
  testWidgets('favorites page filters sorts previews and removes notes', (
    tester,
  ) async {
    final removed = <String>[];
    final notes = <RenrenNote>[
      _note(
        id: '2',
        title: '资料分析速算',
        subject: '行测',
        favoriteTime: '2026-12-24T22:10:00',
      ),
      _note(
        id: '1',
        title: '城乡基层治理',
        subject: '申论',
        favoriteTime: '2026-12-25T21:36:00',
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: NoteFavoritesPage(
          loader: ({String? subject, String? favoriteSort}) async {
            return RenrenNotePage(total: notes.length, list: notes);
          },
          removeFavorite: (id) async => removed.add(id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('我的收藏'), findsOneWidget);
    expect(find.text('城乡基层治理'), findsOneWidget);
    expect(find.text('资料分析速算'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('城乡基层治理')).dy,
      lessThan(tester.getTopLeft(find.text('资料分析速算')).dy),
    );

    await tester.tap(find.byKey(const ValueKey<String>('favorites-sort')));
    await tester.pumpAndSettle();
    expect(find.text('最早收藏'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('资料分析速算')).dy,
      lessThan(tester.getTopLeft(find.text('城乡基层治理')).dy),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('favorites-filter-行测')),
    );
    await tester.pumpAndSettle();
    expect(find.text('资料分析速算'), findsOneWidget);
    expect(find.text('城乡基层治理'), findsNothing);

    await tester.tap(find.text('资料分析速算'));
    await tester.pumpAndSettle();
    expect(find.text('收藏笔记预览'), findsOneWidget);
    expect(find.text('打开完整笔记'), findsOneWidget);
    await tester.tap(find.byTooltip('关闭收藏预览'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('favorite-remove-2')),
    );
    await tester.pumpAndSettle();
    expect(removed, <String>['2']);
    expect(find.text('这个科目还没有收藏'), findsOneWidget);
  });

  testWidgets('favorites empty state exposes go-to-notes action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NoteFavoritesPage(
          loader: ({String? subject, String? favoriteSort}) async {
            return const RenrenNotePage(total: 0, list: <RenrenNote>[]);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('还没有收藏笔记'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('favorites-go-notes')), findsOneWidget);
  });
}
