import 'package:flutter/widgets.dart';

/// Normalizes view metrics before they reach the application.
///
/// MIUI's freeform assistant can launch a portrait Flutter window over a
/// landscape display and report a top inset equal to the full window height.
/// Flutter then reserves the complete window for the app bar, leaving body
/// views with zero height. Real system insets never consume an entire axis.
class GSYMediaQuery {
  static MediaQueryData sanitizeViewInsets(MediaQueryData data) {
    EdgeInsets padding = data.padding;
    EdgeInsets viewPadding = data.viewPadding;

    padding = _sanitizeHorizontal(padding, data.size.width);
    padding = _sanitizeVertical(padding, data.size.height);
    viewPadding = _sanitizeHorizontal(viewPadding, data.size.width);
    viewPadding = _sanitizeVertical(viewPadding, data.size.height);

    if (padding == data.padding && viewPadding == data.viewPadding) {
      return data;
    }

    return data.copyWith(padding: padding, viewPadding: viewPadding);
  }

  static EdgeInsets _sanitizeHorizontal(EdgeInsets insets, double extent) {
    final (left, right) = _sanitizeAxis(insets.left, insets.right, extent);
    return EdgeInsets.fromLTRB(left, insets.top, right, insets.bottom);
  }

  static EdgeInsets _sanitizeVertical(EdgeInsets insets, double extent) {
    final (top, bottom) = _sanitizeAxis(insets.top, insets.bottom, extent);
    return EdgeInsets.fromLTRB(insets.left, top, insets.right, bottom);
  }

  /// An inset occupying the complete axis is the broken freeform value seen on
  /// MIUI. If both sides together fill the axis, clearing one side still leaves
  /// no drawable area, so both are cleared.
  static (double, double) _sanitizeAxis(
    double start,
    double end,
    double extent,
  ) {
    if (!extent.isFinite || extent <= 0) {
      return (start, end);
    }

    var safeStart = start.isFinite && start >= 0 ? start : 0.0;
    var safeEnd = end.isFinite && end >= 0 ? end : 0.0;

    if (safeStart >= extent) {
      safeStart = 0;
    }
    if (safeEnd >= extent) {
      safeEnd = 0;
    }
    if (safeStart + safeEnd >= extent) {
      safeStart = 0;
      safeEnd = 0;
    }

    return (safeStart, safeEnd);
  }
}
