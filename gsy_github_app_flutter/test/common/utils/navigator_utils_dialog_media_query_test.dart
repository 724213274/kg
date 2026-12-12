import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_media_query.dart';
import 'package:gsy_github_app_flutter/common/utils/navigator_utils.dart';

void main() {
  testWidgets('showGSYDialog inherits sanitized freeform metrics', (
    tester,
  ) async {
    const size = Size(369.2, 553.5);
    const brokenMetrics = MediaQueryData(
      size: size,
      padding: EdgeInsets.fromLTRB(0, 553.5, 0, 22.8),
      viewPadding: EdgeInsets.fromLTRB(0, 553.5, 0, 22.8),
    );
    late MediaQueryData dialogMetrics;

    await tester.pumpWidget(
      MediaQuery(
        data: GSYMediaQuery.sanitizeViewInsets(brokenMetrics),
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () {
                NavigatorUtils.showGSYDialog<void>(
                  context: context,
                  builder: (dialogContext) {
                    dialogMetrics = MediaQuery.of(dialogContext);
                    return const SizedBox.shrink();
                  },
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(dialogMetrics.size, size);
    expect(dialogMetrics.padding.top, 0);
  });
}
