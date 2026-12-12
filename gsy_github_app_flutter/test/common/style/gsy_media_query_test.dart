import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_media_query.dart';

void main() {
  group('GSYMediaQuery.sanitizeViewInsets', () {
    test('keeps normal system insets unchanged', () {
      const data = MediaQueryData(
        size: Size(369.2, 553.5),
        padding: EdgeInsets.fromLTRB(8, 24, 8, 16),
        viewPadding: EdgeInsets.fromLTRB(8, 24, 8, 16),
      );

      final result = GSYMediaQuery.sanitizeViewInsets(data);

      expect(result.padding, data.padding);
      expect(result.viewPadding, data.viewPadding);
    });

    test('fixes the MIUI freeform inset that fills the window height', () {
      const data = MediaQueryData(
        size: Size(369.2, 553.5),
        padding: EdgeInsets.fromLTRB(0, 553.5, 0, 22.8),
        viewPadding: EdgeInsets.fromLTRB(0, 553.5, 0, 22.8),
      );

      final result = GSYMediaQuery.sanitizeViewInsets(data);

      expect(result.padding, const EdgeInsets.only(bottom: 22.8));
      expect(result.viewPadding, const EdgeInsets.only(bottom: 22.8));
    });

    test('clears both insets when they jointly consume the complete axis', () {
      const data = MediaQueryData(
        size: Size(320, 240),
        padding: EdgeInsets.fromLTRB(160, 120, 160, 120),
        viewPadding: EdgeInsets.fromLTRB(160, 120, 160, 120),
      );

      final result = GSYMediaQuery.sanitizeViewInsets(data);

      expect(result.padding, EdgeInsets.zero);
      expect(result.viewPadding, EdgeInsets.zero);
    });
  });
}
