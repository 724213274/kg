import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/provider/app_state_provider.dart';

void main() {
  test('app theme switches between light and dark modes', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(appThemeStateProvider).brightness, Brightness.light);

    container.read(appThemeStateProvider.notifier).changeBrightness(true);
    expect(container.read(appThemeStateProvider).brightness, Brightness.dark);

    container.read(appThemeStateProvider.notifier).changeBrightness(false);
    expect(container.read(appThemeStateProvider).brightness, Brightness.light);
  });
}
