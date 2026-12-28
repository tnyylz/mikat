import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Application light and dark themes following the Stitch "Noor Sanctuary"
/// design system (`PROJE.md` Section 4).
abstract final class AppTheme {
  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.lightPrimary,
          onPrimary: Colors.white,
          primaryContainer: AppColors.emerald,
          onPrimaryContainer: AppColors.lightText,
          secondary: Color(0xFF4E635A),
          onSecondary: Colors.white,
          secondaryContainer: Color(0xFFCEE5DA),
          onSecondaryContainer: Color(0xFF0B1F18),
          tertiary: Color(0xFF854F54),
          onTertiary: Colors.white,
          surface: AppColors.lightCard,
          onSurface: AppColors.lightText,
          onSurfaceVariant: AppColors.lightMutedText,
          outline: Color(0xFFE2E8F0),
          outlineVariant: AppColors.lightBorder,
          error: Color(0xFFBA1A1A),
        ),
        colors: AppThemeColors.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.lightText,
          primaryContainer: AppColors.emerald,
          onPrimaryContainer: AppColors.lightText,
          secondary: Color(0xFFB5CCC1),
          onSecondary: Color(0xFF0B1F18),
          secondaryContainer: Color(0xFF374B43),
          onSecondaryContainer: Color(0xFFD1E8DD),
          tertiary: Color(0xFFF9B5BA),
          onTertiary: Color(0xFF350E14),
          surface: AppColors.darkCard,
          onSurface: AppColors.darkText,
          onSurfaceVariant: AppColors.darkMutedText,
          outline: Color(0xFF3C4B36),
          outlineVariant: AppColors.darkBorder,
          error: Color(0xFFFFB4AB),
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

  /// Editorial italic serif (Playfair Display) for translated scripture.
  static TextStyle serifItalicStyle({
    double fontSize = 24,
    Color? color,
    double height = 1.3,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return TextStyle(
      fontFamily: AppTokens.serifFontFamily,
      fontStyle: FontStyle.italic,
      fontSize: fontSize,
      height: height,
      color: color,
      fontWeight: fontWeight,
      fontVariations: <FontVariation>[
        FontVariation('wght', fontWeight.value.toDouble()),
      ],
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required AppThemeColors colors,
  }) {
    const pillShape = RoundedRectangleBorder(
      borderRadius: AppTokens.pillBorderRadius,
    );
    const minButtonSize = Size(
      AppTokens.minTouchTarget,
      AppTokens.minTouchTarget,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTokens.uiFontFamily,
    );

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      textTheme: base.textTheme.copyWith(
        displaySmall: base.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w300,
          letterSpacing: -1.2,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        labelSmall: base.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: AppTokens.uiFontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppTokens.cardBorderRadius,
          side: BorderSide(color: colors.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.border, space: 1),
      chipTheme: base.chipTheme.copyWith(
        shape: pillShape,
        side: BorderSide(color: colors.border),
        selectedColor: AppColors.emerald.withValues(alpha: 0.2),
        labelStyle: TextStyle(
          fontFamily: AppTokens.uiFontFamily,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButtonSize,
          shape: pillShape,
          textStyle: const TextStyle(
            fontFamily: AppTokens.uiFontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButtonSize,
          shape: pillShape,
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minButtonSize,
          shape: pillShape,
          foregroundColor: colorScheme.primary,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.emerald;
          }
          return colorScheme.outline;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.primary,
        titleTextStyle: TextStyle(
          fontFamily: AppTokens.uiFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
        subtitleTextStyle: TextStyle(
          fontFamily: AppTokens.uiFontFamily,
          fontSize: 13,
          color: colors.mutedText,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        indicatorColor: AppColors.emerald.withValues(alpha: 0.18),
        indicatorShape: pillShape,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.primary);
          }
          return IconThemeData(color: colors.mutedText);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontFamily: AppTokens.uiFontFamily,
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colors.mutedText,
          );
        }),
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }
}
