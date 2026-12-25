import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/common/localization/l10n/app_localizations.dart';
import 'package:gsy_github_app_flutter/page/my_page.dart';
import 'package:gsy_github_app_flutter/redux/gsy_state.dart';
import 'package:redux/redux.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('my page opens avatar lightbox and closes on second tap', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final store = Store<GSYState>(
      appReducer,
      initialState: GSYState(),
    );
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        child: StoreProvider<GSYState>(
          store: store,
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: MyPage()),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.byKey(const ValueKey<String>('my-favorites-entry')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey<String>('my-avatar')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('avatar-preview-overlay')),
      findsOneWidget,
    );
    expect(find.text('点击大图或蒙层任意位置关闭'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('avatar-preview-overlay')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('avatar-preview-overlay')),
      findsNothing,
    );
  });
}
