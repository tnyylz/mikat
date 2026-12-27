import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';

double _contrastRatio(Color foreground, Color background) {
  final l1 = foreground.computeLuminance();
  final l2 = background.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('AppTokens', () {
    test('matches spacing, radius, touch target, and fonts from PROJE.md', () {
      expect(AppTokens.spaceXs, 4.0);
      expect(AppTokens.spaceSm, 8.0);
      expect(AppTokens.spaceMd, 16.0);
      expect(AppTokens.spaceLg, 24.0);
      expect(AppTokens.cardRadius, 12.0);
      expect(AppTokens.minTouchTarget, 48.0);
      expect(AppTokens.uiFontFamily, 'Inter');
      expect(AppTokens.arabicFontFamily, 'AmiriQuran');
    });
  });

  group('AppTheme light and dark palettes', () {
    test('light theme matches PROJE.md colors', () {
      final theme = AppTheme.light;
      final extension = theme.extension<AppThemeColors>()!;

      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF6F4EE));
      expect(theme.cardTheme.color, const Color(0xFFFFFFFF));
      expect(theme.colorScheme.primary, const Color(0xFF1F5C4D));
      expect(theme.colorScheme.onSurface, const Color(0xFF1E2A26));
      expect(extension.accentOrnament, const Color(0xFFC9A25E));
    });

    test('dark theme matches PROJE.md colors', () {
      final theme = AppTheme.dark;
      final extension = theme.extension<AppThemeColors>()!;

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF101815));
      expect(theme.cardTheme.color, const Color(0xFF1A2622));
      expect(theme.colorScheme.primary, const Color(0xFF2F7A66));
      expect(theme.colorScheme.onSurface, const Color(0xFFECEFEA));
      expect(extension.accentOrnament, const Color(0xFFD4B374));
    });

    test('gold accent is not used as text or primary/secondary on light theme',
        () {
      final theme = AppTheme.light;

      expect(theme.colorScheme.onSurface, isNot(AppColors.lightAccent));
      expect(theme.colorScheme.primary, isNot(AppColors.lightAccent));
      expect(theme.colorScheme.secondary, isNot(AppColors.lightAccent));
    });

    test('text contrast ratios meet WCAG AA (>= 4.5:1)', () {
      expect(
        _contrastRatio(AppColors.lightText, AppColors.lightBackground),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.lightText, AppColors.lightCard),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.lightMutedText, AppColors.lightBackground),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.lightMutedText, AppColors.lightCard),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, AppColors.lightPrimary),
        greaterThanOrEqualTo(4.5),
      );

      expect(
        _contrastRatio(AppColors.darkText, AppColors.darkBackground),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.darkText, AppColors.darkCard),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.darkMutedText, AppColors.darkBackground),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.darkMutedText, AppColors.darkCard),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, AppColors.darkPrimary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('arabicTextStyle uses AmiriQuran font family', () {
      final style = AppTheme.arabicTextStyle();

      expect(style.fontFamily, 'AmiriQuran');
      expect(style.fontSize, 24);
      expect(style.height, 2.0);
    });
  });
}
