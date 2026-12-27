import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Application light and dark themes following `PROJE.md` (Section 4).
abstract final class AppTheme {
  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.lightPrimary,
          onPrimary: Colors.white,
          secondary: AppColors.lightPrimary,
          onSecondary: Colors.white,
          surface: AppColors.lightCard,
          onSurface: AppColors.lightText,
          outline: AppColors.lightAccent,
        ),
        colors: AppThemeColors.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.darkPrimary,
          onPrimary: Colors.white,
          secondary: AppColors.darkPrimary,
          onSecondary: Colors.white,
          surface: AppColors.darkCard,
          onSurface: AppColors.darkText,
          outline: AppColors.darkAccent,
        ),
        colors: AppThemeColors.dark,
      );

  /// Helper text style for Arabic Quranic text using embedded Amiri Quran.
  static TextStyle arabicTextStyle({
    double fontSize = 24,
    Color? color,
    double height = 2.0,
  }) {
    return TextStyle(
      fontFamily: AppTokens.arabicFontFamily,
      fontSize: fontSize,
      height: height,
      color: color,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required AppThemeColors colors,
  }) {
    const buttonShape = RoundedRectangleBorder(
      borderRadius: AppTokens.cardBorderRadius,
    );
    const minButtonSize = Size(
      AppTokens.minTouchTarget,
      AppTokens.minTouchTarget,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTokens.uiFontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: colors.background,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: AppTokens.cardBorderRadius,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButtonSize,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButtonSize,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minButtonSize,
          shape: buttonShape,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.card,
        elevation: 0,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.14),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.primary);
          }
          return IconThemeData(color: colors.mutedText);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontFamily: AppTokens.uiFontFamily,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colorScheme.onSurface
                : colors.mutedText,
          );
        }),
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }
}
