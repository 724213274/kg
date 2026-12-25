import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/note/note_read_aloud_bar.dart';

void main() {
  testWidgets('note detail renders read-aloud controls', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: NoteReadAloudBar(
            title: '城乡基层治理',
            plainText: '总论点、分论点和结尾段落。',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('note-read-aloud-bar')), findsOneWidget);
    expect(find.text('朗读笔记'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('note-read-toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('note-read-speed')), findsOneWidget);
  });
}
