import 'package:material_ui/material_ui.dart';

/// Shared design tokens from the Stitch "Noor Sanctuary" design system
/// (`PROJE.md` Section 4).
abstract final class AppTokens {
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 32.0;

  /// Grid gutter between Quick Access tiles.
  static const double gutter = 12.0;

  /// Default card / tile radius (`rounded-2xl`).
  static const double cardRadius = 16.0;
  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(cardRadius),
  );

  /// Large feature card radius.
  static const double cardRadiusLg = 24.0;
  static const BorderRadius cardBorderRadiusLg = BorderRadius.all(
    Radius.circular(cardRadiusLg),
  );

  /// Pill / fully rounded radius for chips, nav, and buttons.
  static const BorderRadius pillBorderRadius = BorderRadius.all(
    Radius.circular(999),
  );

  static const double minTouchTarget = 48.0;

  /// Diffused ambient shadow for feature cards (`shadow-soft`).
  static const List<BoxShadow> softShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 20,
      spreadRadius: -2,
      offset: Offset(0, 4),
    ),
  ];

  /// Emerald glow for the primary floating action button (`shadow-glow`).
  static const List<BoxShadow> glowShadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x4D13EC13),
      blurRadius: 15,
    ),
  ];

  static const String uiFontFamily = 'Inter';
  static const String arabicFontFamily = 'AmiriQuran';

  /// Editorial italic serif used for translated scripture (Playfair Display).
  static const String serifFontFamily = 'PlayfairDisplay';
}
