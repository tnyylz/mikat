import 'package:material_ui/material_ui.dart';

/// Exact light and dark color palette defined in `PROJE.md` (Section 4).
abstract final class AppColors {
  // Light palette
  static const Color lightBackground = Color(0xFFF6F4EE);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFF1F5C4D);

  /// Ornament and border accent ONLY.
  /// Never use this color for text on light backgrounds (contrast rule).
  static const Color lightAccent = Color(0xFFC9A25E);
  static const Color lightText = Color(0xFF1E2A26);
  static const Color lightMutedText = Color(0xFF4A5953);

  // Dark palette
  static const Color darkBackground = Color(0xFF101815);
  static const Color darkCard = Color(0xFF1A2622);
  static const Color darkPrimary = Color(0xFF2F7A66);

  /// Ornament and border accent.
  static const Color darkAccent = Color(0xFFD4B374);
  static const Color darkText = Color(0xFFECEFEA);
  static const Color darkMutedText = Color(0xFFB5C0BA);
}

/// Custom semantic colors attached to [ThemeData.extensions].
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.background,
    required this.card,
    required this.accentOrnament,
    required this.mutedText,
  });

  final Color background;
  final Color card;

  /// Gold accent reserved for decorative borders, frames, and ornaments.
  /// Do NOT use for body text on light surfaces.
  final Color accentOrnament;

  final Color mutedText;

  static const AppThemeColors light = AppThemeColors(
    background: AppColors.lightBackground,
    card: AppColors.lightCard,
    accentOrnament: AppColors.lightAccent,
    mutedText: AppColors.lightMutedText,
  );

  static const AppThemeColors dark = AppThemeColors(
    background: AppColors.darkBackground,
    card: AppColors.darkCard,
    accentOrnament: AppColors.darkAccent,
    mutedText: AppColors.darkMutedText,
  );

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? card,
    Color? accentOrnament,
    Color? mutedText,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      card: card ?? this.card,
      accentOrnament: accentOrnament ?? this.accentOrnament,
      mutedText: mutedText ?? this.mutedText,
    );
  }

  @override
  AppThemeColors lerp(covariant ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      accentOrnament: Color.lerp(accentOrnament, other.accentOrnament, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
    );
  }
}
