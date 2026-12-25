import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/home/widget/note_bottom_bar.dart';

void main() {
  Widget buildBar({required List<int> taps, required List<int> doubleTaps}) {
    return MaterialApp(
      home: Scaffold(
        body: NoteBottomBar(
          selectedIndex: 0,
          onTap: taps.add,
          onDoubleTap: doubleTaps.add,
        ),
      ),
    );
  }

  testWidgets('底部 Tab 首次点击立即触发，不等待双击超时', (tester) async {
    final taps = <int>[];
    final doubleTaps = <int>[];

    await tester.pumpWidget(buildBar(taps: taps, doubleTaps: doubleTaps));

    await tester.tap(find.text('我的'));
    expect(taps, <int>[1]);
    expect(doubleTaps, isEmpty);
  });

  testWidgets('底部 Tab 双击仅第二次触发回顶', (tester) async {
    final taps = <int>[];
    final doubleTaps = <int>[];

    await tester.pumpWidget(buildBar(taps: taps, doubleTaps: doubleTaps));

    await tester.tap(find.text('我的'));
    expect(taps, <int>[1]);
    expect(doubleTaps, isEmpty);

    await tester.tap(find.text('我的'));
    expect(taps, <int>[1]);
    expect(doubleTaps, <int>[1]);
  });

  testWidgets('超过双击窗口后再次点击按新单击处理', (tester) async {
    final taps = <int>[];
    final doubleTaps = <int>[];

    await tester.pumpWidget(buildBar(taps: taps, doubleTaps: doubleTaps));

    await tester.tap(find.text('我的'));
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 1));
    await tester.tap(find.text('我的'));

    expect(taps, <int>[1, 1]);
    expect(doubleTaps, isEmpty);
  });

  testWidgets('悬浮双项 Dock 使用新图标且内容垂直居中', (tester) async {
    final taps = <int>[];
    final doubleTaps = <int>[];

    await tester.pumpWidget(buildBar(taps: taps, doubleTaps: doubleTaps));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.description_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);

    final barRect = tester.getRect(find.byType(NoteBottomBar));
    final noteContentRect = tester.getRect(
      find.byKey(const ValueKey<String>('note-tab-content')),
    );
    final myContentRect = tester.getRect(
      find.byKey(const ValueKey<String>('my-tab-content')),
    );

    expect(barRect.height, 80);
    expect(
      (noteContentRect.center.dy - myContentRect.center.dy).abs(),
      lessThanOrEqualTo(0.5),
    );
    expect(noteContentRect.center.dy, lessThan(barRect.bottom));
  });
}
