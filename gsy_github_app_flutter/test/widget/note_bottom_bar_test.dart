import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

  testWidgets('手账 SVG 图标与文字在 56px 底栏内垂直居中', (tester) async {
    final taps = <int>[];
    final doubleTaps = <int>[];

    await tester.pumpWidget(buildBar(taps: taps, doubleTaps: doubleTaps));
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsNWidgets(2));

    final barRect = tester.getRect(find.byType(NoteBottomBar));
    final noteContentRect = tester.getRect(
      find.byKey(const ValueKey<String>('note-tab-content')),
    );
    final myContentRect = tester.getRect(
      find.byKey(const ValueKey<String>('my-tab-content')),
    );

    expect(barRect.height, 56);
    expect(
      (noteContentRect.center.dy - barRect.center.dy).abs(),
      lessThanOrEqualTo(0.5),
    );
    expect(
      (myContentRect.center.dy - barRect.center.dy).abs(),
      lessThanOrEqualTo(0.5),
    );
  });
}
