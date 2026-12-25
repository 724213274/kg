import 'package:flutter/material.dart';

/// Visual tokens for the v11 note prototype: soft indigo/violet gradients,
/// porcelain surfaces, warm accent and calm blue-grey typography.
abstract final class NoteColors {
  static const Color background = Color(0xFFF4F6FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF131A2D);
  static const Color ink2 = Color(0xFF5B6480);
  static const Color ink3 = Color(0xFF929AB2);
  static const Color line = Color(0xFFE8ECF5);
  static const Color soft = Color(0xFFF1F4FB);
  static const Color primary = Color(0xFF4C5BFF);
  static const Color primary2 = Color(0xFF7B5CFF);
  static const Color primarySoft = Color(0xFFEEF0FF);
  static const Color accent = Color(0xFFFF7A45);
  static const Color accent2 = Color(0xFFFF9F43);
  static const Color accentSoft = Color(0xFFFFF1E8);
  static const Color green = Color(0xFF0F9D66);
  static const Color greenSoft = Color(0xFFE7F8F0);
  static const Color warning = Color(0xFFD98A17);
  static const Color warningSoft = Color(0xFFFFF4DC);
  static const Color danger = Color(0xFFE24E4E);
  static const Color dangerSoft = Color(0xFFFFF0F0);
  static const Color violetSoft = Color(0xFFF2EDFF);
  static const Color mediaBackdrop = Color(0xFF0F1224);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF3F4DFF), Color(0xFF6353F2), Color(0xFF9B68EF)],
    stops: <double>[0, 0.52, 1],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFFFF9A55), Color(0xFFFF6B5C)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF4C5BFF), Color(0xFF7B5CFF)],
  );

  // Compatibility aliases kept for older widgets and tests.
  static const Color pineInk = Color(0xFF131A2D);
  static const Color porcelain = background;
  static const Color paper = surface;
  static const Color graphite = ink;
  static const Color slate = ink2;
  static const Color coral = accent;
  static const Color olive = green;
  static const Color hairline = line;
  static const Color ruledPaper = surface;
  static const Color ruledLine = line;
  static const Color inkHand = ink;
}

class NoteThemeData {
  final Color background;
  final Color surface;
  final Color text;
  final Color subtext;
  final Color textMuted;
  final Color border;
  final Color soft;
  final Color inkHand;
  final Color mediaBackdrop;
  final Color header;
  final Color coral;
  final Color olive;
  final Color primary;
  final Color primary2;
  final Color primarySoft;
  final Color accent;
  final Color accentSoft;
  final Color green;
  final Color greenSoft;
  final Color danger;
  final Color dangerSoft;

  const new({
    required this.background,
    required this.surface,
    required this.text,
    required this.subtext,
    required this.textMuted,
    required this.border,
    required this.soft,
    required this.inkHand,
    required this.mediaBackdrop,
    required this.header,
    required this.coral,
    required this.olive,
    required this.primary,
    required this.primary2,
    required this.primarySoft,
    required this.accent,
    required this.accentSoft,
    required this.green,
    required this.greenSoft,
    required this.danger,
    required this.dangerSoft,
  });

  static const light = NoteThemeData(
    background: NoteColors.background,
    surface: NoteColors.surface,
    text: NoteColors.ink,
    subtext: NoteColors.ink2,
    textMuted: NoteColors.ink3,
    border: NoteColors.line,
    soft: NoteColors.soft,
    inkHand: NoteColors.ink,
    mediaBackdrop: NoteColors.mediaBackdrop,
    header: NoteColors.ink,
    coral: NoteColors.primary,
    olive: NoteColors.green,
    primary: NoteColors.primary,
    primary2: NoteColors.primary2,
    primarySoft: NoteColors.primarySoft,
    accent: NoteColors.accent,
    accentSoft: NoteColors.accentSoft,
    green: NoteColors.green,
    greenSoft: NoteColors.greenSoft,
    danger: NoteColors.danger,
    dangerSoft: NoteColors.dangerSoft,
  );

  static const dark = NoteThemeData(
    background: Color(0xFF0E1020),
    surface: Color(0xFF171B30),
    text: Color(0xFFF5F6FF),
    subtext: Color(0xFFA4ABC6),
    textMuted: Color(0xFF77809E),
    border: Color(0xFF2B304B),
    soft: Color(0xFF202541),
    inkHand: Color(0xFFF5F6FF),
    mediaBackdrop: Color(0xFF060814),
    header: Color(0xFF1B2148),
    coral: Color(0xFF7B8AFF),
    olive: Color(0xFF43C995),
    primary: Color(0xFF7B8AFF),
    primary2: Color(0xFFA58CFF),
    primarySoft: Color(0xFF242B5A),
    accent: Color(0xFFFF9A66),
    accentSoft: Color(0xFF3A2A28),
    green: Color(0xFF43C995),
    greenSoft: Color(0xFF163B30),
    danger: Color(0xFFFF7474),
    dangerSoft: Color(0xFF3A2028),
  );
}

extension NoteThemeContext on BuildContext {
  NoteThemeData get noteTheme => Theme.of(this).brightness == Brightness.dark
      ? NoteThemeData.dark
      : NoteThemeData.light;
}

abstract final class NoteMetrics {
  static const double contentMaxWidth = 720;
  static const double cardRadius = 24;
  static const double controlRadius = 14;
  static const double heroRadius = 26;
  static const double dockRadius = 24;
  static const double pagePadding = 16;
  static const double headerHeight = 56;

  static const List<BoxShadow> cardShadow = <BoxShadow>[
    BoxShadow(color: Color(0x14273859), blurRadius: 28, offset: Offset(0, 10)),
  ];

  static const List<BoxShadow> softShadow = <BoxShadow>[
    BoxShadow(color: Color(0x0F273859), blurRadius: 18, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> dockShadow = <BoxShadow>[
    BoxShadow(color: Color(0x24273859), blurRadius: 32, offset: Offset(0, 14)),
  ];

  static const List<BoxShadow> floatingShadow = <BoxShadow>[
    BoxShadow(color: Color(0x6BFF6A56), blurRadius: 28, offset: Offset(0, 14)),
  ];
}

abstract final class NoteTextStyles {
  static const String serifFamily = 'NoteSerifSC';
  static const String sansFamily = 'NoteSansSC';

  static const TextStyle chromeTitle = TextStyle(
    color: Colors.white,
    fontFamily: sansFamily,
    fontSize: 17,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
  );

  static const TextStyle heroTitle = TextStyle(
    color: Colors.white,
    fontFamily: sansFamily,
    fontSize: 22,
    height: 1.3,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
  );

  static const TextStyle cardTitle = TextStyle(
    color: NoteColors.ink,
    fontFamily: sansFamily,
    fontSize: 17.2,
    height: 1.42,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.1,
  );

  static const TextStyle detailTitle = TextStyle(
    color: NoteColors.ink,
    fontFamily: sansFamily,
    fontSize: 24,
    height: 1.38,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
  );

  static const TextStyle body = TextStyle(
    color: Color(0xFF333D56),
    fontFamily: sansFamily,
    fontSize: 15,
    height: 1.85,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle summary = TextStyle(
    color: NoteColors.ink2,
    fontFamily: sansFamily,
    fontSize: 12.9,
    height: 1.66,
  );

  static const TextStyle meta = TextStyle(
    color: NoteColors.ink2,
    fontFamily: sansFamily,
    fontSize: 11.5,
    height: 1.4,
  );

  static const TextStyle sectionLabel = TextStyle(
    color: NoteColors.ink3,
    fontFamily: sansFamily,
    fontSize: 11.3,
    height: 1.4,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.8,
  );
}
