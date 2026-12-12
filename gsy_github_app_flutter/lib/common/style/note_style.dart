import 'package:flutter/material.dart';

/// Visual tokens shared by the note redesign and the updated profile page.
///
/// The colors intentionally stay independent from the user-selectable app
/// theme: the note experience uses a stable ink-and-paper reading surface.
abstract final class NoteColors {
  static const Color pineInk = Color(0xFF1E2B27);
  static const Color porcelain = Color(0xFFF4F7F8);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color graphite = Color(0xFF1B2220);
  static const Color slate = Color(0xFF5E6B68);
  static const Color coral = Color(0xFFE2574C);
  static const Color olive = Color(0xFF6F7B3A);
  static const Color hairline = Color(0xFFDDE3E3);
  static const Color ruledPaper = Color(0xFFFBFCFC);
  static const Color ruledLine = Color(0xFFC9D6DB);
  static const Color inkHand = Color(0xFF22313A);
  static const Color mediaBackdrop = Color(0xFF101310);
}

class NoteThemeData {
  final Color background;
  final Color surface;
  final Color text;
  final Color subtext;
  final Color border;
  final Color ruledPaper;
  final Color ruledLine;
  final Color inkHand;
  final Color mediaBackdrop;
  final Color header;
  final Color coral;
  final Color olive;

  const new({
    required this.background,
    required this.surface,
    required this.text,
    required this.subtext,
    required this.border,
    required this.ruledPaper,
    required this.ruledLine,
    required this.inkHand,
    required this.mediaBackdrop,
    required this.header,
    required this.coral,
    required this.olive,
  });

  static const light = NoteThemeData(
    background: NoteColors.porcelain,
    surface: NoteColors.paper,
    text: NoteColors.graphite,
    subtext: NoteColors.slate,
    border: NoteColors.hairline,
    ruledPaper: NoteColors.ruledPaper,
    ruledLine: NoteColors.ruledLine,
    inkHand: NoteColors.inkHand,
    mediaBackdrop: NoteColors.mediaBackdrop,
    header: NoteColors.pineInk,
    coral: NoteColors.coral,
    olive: NoteColors.olive,
  );

  static const dark = NoteThemeData(
    background: Color(0xFF18211E),
    surface: Color(0xFF202A27),
    text: Color(0xFFF3F6F4),
    subtext: Color(0xFFAAB5B1),
    border: Color(0xFF34413D),
    ruledPaper: Color(0xFF26312D),
    ruledLine: Color(0xFF40504A),
    inkHand: Color(0xFFE4EBE7),
    mediaBackdrop: Color(0xFF090C0A),
    header: Color(0xFF1E2B27),
    coral: Color(0xFFE2574C),
    olive: Color(0xFF9AA866),
  );
}

extension NoteThemeContext on BuildContext {
  NoteThemeData get noteTheme => Theme.of(this).brightness == Brightness.dark
      ? NoteThemeData.dark
      : NoteThemeData.light;
}

abstract final class NoteMetrics {
  static const double contentMaxWidth = 720;
  static const double cardRadius = 14;
  static const double controlRadius = 10;
  static const double pagePadding = 16;
  static const double headerHeight = 56;

  static const List<BoxShadow> cardShadow = <BoxShadow>[
    BoxShadow(color: Color(0x0F1E2B27), blurRadius: 2, offset: Offset(0, 1)),
  ];
}

abstract final class NoteTextStyles {
  static const String serifFamily = 'NoteSerifSC';
  static const String sansFamily = 'NoteSansSC';

  static const TextStyle chromeTitle = TextStyle(
    color: NoteColors.porcelain,
    fontSize: 17,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  static const TextStyle cardTitle = TextStyle(
    color: NoteColors.graphite,
    fontFamily: serifFamily,
    fontSize: 18,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  static const TextStyle detailTitle = TextStyle(
    color: NoteColors.graphite,
    fontFamily: serifFamily,
    fontSize: 24,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  static const TextStyle body = TextStyle(
    color: NoteColors.graphite,
    fontFamily: sansFamily,
    fontSize: 17,
    height: 1.75,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle summary = TextStyle(
    color: NoteColors.slate,
    fontSize: 15,
    height: 1.6,
  );

  static const TextStyle meta = TextStyle(
    color: NoteColors.slate,
    fontSize: 12,
    height: 1.4,
    letterSpacing: 0.2,
  );

  static const TextStyle sectionLabel = TextStyle(
    color: NoteColors.slate,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );
}
