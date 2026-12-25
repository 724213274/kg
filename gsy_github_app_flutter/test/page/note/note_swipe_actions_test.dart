import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/note/note_swipe_actions.dart';

void main() {
  Future<void> pumpTile(
    WidgetTester tester, {
    required bool showEdit,
    required VoidCallback onTap,
    required VoidCallback onEdit,
    required Future<bool> Function() onDelete,
    required VoidCallback onDeleted,
  }) async {
    await tester.binding.setSurfaceSize(const Size(393, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var removed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!removed)
                  NoteSwipeActionTile(
                    open: false,
                    showEdit: showEdit,
                    onOpenRequested: () {},
                    onTap: onTap,
                    onEdit: onEdit,
                    onDelete: onDelete,
                    onDeleted: () {
                      setState(() => removed = true);
                      onDeleted();
                    },
                    child: const SizedBox(
                      key: ValueKey('note-card-body'),
                      height: 110,
                      child: ColoredBox(
                        color: Colors.white,
                        child: Center(child: Text('note-card')),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('普通笔记左滑显示编辑和删除并可进入编辑', (tester) async {
    var editCount = 0;
    await pumpTile(
      tester,
      showEdit: true,
      onTap: () {},
      onEdit: () => editCount += 1,
      onDelete: () async => false,
      onDeleted: () {},
    );

    await tester.drag(
      find.byKey(const ValueKey('note-card-body')),
      const Offset(-180, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('删除'), findsOneWidget);

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(editCount, 1);
  });

  testWidgets('草稿左滑只有删除，点击卡片直接进入编辑', (tester) async {
    var tapCount = 0;
    var deleteCount = 0;
    var deletedCount = 0;
    await pumpTile(
      tester,
      showEdit: false,
      onTap: () => tapCount += 1,
      onEdit: () {},
      onDelete: () async {
        deleteCount += 1;
        return true;
      },
      onDeleted: () => deletedCount += 1,
    );

    await tester.tap(find.byKey(const ValueKey('note-card-body')));
    await tester.pump();
    expect(tapCount, 1);

    await tester.drag(
      find.byKey(const ValueKey('note-card-body')),
      const Offset(-140, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('编辑'), findsNothing);
    expect(find.text('删除'), findsOneWidget);

    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(deleteCount, 1);
    expect(deletedCount, 1);
  });

  testWidgets('小幅左滑不会展开操作托盘，避免列表误触', (tester) async {
    await pumpTile(
      tester,
      showEdit: true,
      onTap: () {},
      onEdit: () {},
      onDelete: () async => false,
      onDeleted: () {},
    );

    final cardFinder = find.byKey(const ValueKey('note-card-body'));
    final closedLeft = tester.getTopLeft(cardFinder).dx;
    await tester.drag(cardFinder, const Offset(-48, 0));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(cardFinder).dx, closeTo(closedLeft, 0.5));
  });

  testWidgets('操作托盘展开后轻微右滑即可关闭', (tester) async {
    await pumpTile(
      tester,
      showEdit: true,
      onTap: () {},
      onEdit: () {},
      onDelete: () async => false,
      onDeleted: () {},
    );

    final cardFinder = find.byKey(const ValueKey('note-card-body'));
    final closedLeft = tester.getTopLeft(cardFinder).dx;

    await tester.drag(cardFinder, const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(cardFinder).dx, lessThan(closedLeft));

    // 从操作按钮区域右滑也能被整行手势捕获并关闭。
    await tester.drag(find.text('删除'), const Offset(26, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(cardFinder).dx, closeTo(closedLeft, 0.5));
  });
}
