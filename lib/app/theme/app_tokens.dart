import 'package:material_ui/material_ui.dart';

/// Shared design tokens defined in `PROJE.md` (Section 4).
abstract final class AppTokens {
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;

  static const double cardRadius = 12.0;
  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(cardRadius),
  );

  static const double minTouchTarget = 48.0;

  static const String uiFontFamily = 'Inter';
  static const String arabicFontFamily = 'AmiriQuran';
}
