import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

/// Web-lite no-op telemetry.
///
/// The native build uses a performance monitor backed by dart:ffi. Browsers
/// keep the same call surface without native collection.
class GsyPerformanceNavigation {
  NavigatorObserver createRootObserver() => NavigatorObserver();

  NavigatorObserver createDetailObserver({
    required bool Function(Route<dynamic> route) isPlaceholder,
  }) => NavigatorObserver();

  void resetHome() {}

  void selectHomeTab(int index) {}

  void detailDetached(NavigatorObserver owner) {}

  void synchronize() {}
}

class GsyPerformanceTelemetry {
  new _();

  static final instance = GsyPerformanceTelemetry._();

  final navigation = GsyPerformanceNavigation();

  void start() {}

  HttpClientAdapter wrapDioAdapter(HttpClientAdapter inner) => inner;

  http.Client createHttpClient() => http.Client();
}
