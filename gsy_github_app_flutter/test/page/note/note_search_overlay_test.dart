import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/note/note_design.dart';
import 'package:gsy_github_app_flutter/page/note/note_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'renren_token': 'test-token',
    });
  });

  testWidgets('搜索在头卡下方内联展开，不遮挡列表且不会自动获取焦点', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: Size(393, 852)),
          child: NotePage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final state = tester.state<NotePageState>(find.byType(NotePage));
    final summaryFinder = find.byType(NoteWeeklySummary);
    final summaryTopBefore = tester.getTopLeft(summaryFinder).dy;

    state.toggleSearch();
    await tester.pumpAndSettle();

    final summaryTopAfter = tester.getTopLeft(summaryFinder).dy;
    expect(summaryTopAfter, summaryTopBefore);

    final searchPanel = find.byKey(const ValueKey<String>('note-search-panel'));
    expect(searchPanel, findsOneWidget);
    expect(
      find.ancestor(of: searchPanel, matching: find.byType(CustomScrollView)),
      findsOneWidget,
      reason: '搜索栏应内联位于头卡下方，跟随列表滚动而不是全屏遮罩',
    );

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.focusNode!.hasFocus, isFalse);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(textField.focusNode!.hasFocus, isTrue);

    state.toggleSearch();
    await tester.pumpAndSettle();
    expect(textField.focusNode!.hasFocus, isFalse);
  });
}
