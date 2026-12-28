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
      expect(AppTokens.spaceXl, 32.0);
      expect(AppTokens.cardRadius, 16.0);
      expect(AppTokens.cardRadiusLg, 24.0);
      expect(AppTokens.minTouchTarget, 48.0);
      expect(AppTokens.uiFontFamily, 'Inter');
      expect(AppTokens.arabicFontFamily, 'AmiriQuran');
      expect(AppTokens.serifFontFamily, 'PlayfairDisplay');
    });
  });

  group('AppTheme light and dark palettes', () {
    test('light theme matches Stitch Noor Sanctuary colors', () {
      final theme = AppTheme.light;
      final extension = theme.extension<AppThemeColors>()!;

      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFFCFDFC));
      expect(theme.cardTheme.color, const Color(0xFFFFFFFF));
      expect(theme.colorScheme.primary, const Color(0xFF006E01));
      expect(theme.colorScheme.onSurface, const Color(0xFF0F172A));
      expect(extension.accentOrnament, const Color(0xFF13EC13));
    });

    test('dark theme matches Stitch Noor Sanctuary colors', () {
      final theme = AppTheme.dark;
      final extension = theme.extension<AppThemeColors>()!;

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF101810));
      expect(theme.cardTheme.color, const Color(0xFF1A241A));
      expect(theme.colorScheme.primary, const Color(0xFF13EC13));
      expect(theme.colorScheme.onSurface, const Color(0xFFE8F5DF));
      expect(extension.accentOrnament, const Color(0xFF13EC13));
    });

    test('vibrant emerald is not used as text or light primary color', () {
      final theme = AppTheme.light;

      expect(theme.colorScheme.onSurface, isNot(AppColors.emerald));
      expect(theme.colorScheme.primary, isNot(AppColors.emerald));
      expect(theme.colorScheme.secondary, isNot(AppColors.emerald));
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
        _contrastRatio(AppColors.primary, AppColors.lightCard),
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
        _contrastRatio(AppColors.lightText, AppColors.darkPrimary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('arabicTextStyle and serifItalicStyle use embedded fonts', () {
      final arabic = AppTheme.arabicTextStyle();
      expect(arabic.fontFamily, 'AmiriQuran');
      expect(arabic.fontSize, 24);
      expect(arabic.height, 2.0);

      final serif = AppTheme.serifItalicStyle();
      expect(serif.fontFamily, 'PlayfairDisplay');
      expect(serif.fontStyle, FontStyle.italic);
    });
  });
}
