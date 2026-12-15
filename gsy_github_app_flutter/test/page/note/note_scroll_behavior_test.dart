import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/note/note_scroll_behavior.dart';

void main() {
  testWidgets('短内容不产生滚动位移，但下拉仍可触发刷新', (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = ScrollController();
    addTearDown(controller.dispose);
    final refreshCompleter = Completer<void>();
    var refreshCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NoteRefreshSurface(
            lockScroll: true,
            controller: controller,
            onRefresh: () {
              refreshCount += 1;
              return refreshCompleter.future;
            },
            slivers: const [
              SliverToBoxAdapter(child: SizedBox(height: 120)),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('short-note-layout')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.position.maxScrollExtent, 0);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(controller.position.pixels, 0);
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);

    await tester.drag(find.text('short-note-layout'), const Offset(0, 120));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(refreshCount, 1);
    expect(controller.position.pixels, 0);
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);

    refreshCompleter.complete();
    await tester.pumpAndSettle();
  });
}
