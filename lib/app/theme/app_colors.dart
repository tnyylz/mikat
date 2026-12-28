import 'package:material_ui/material_ui.dart';

/// Light and dark color palette from the Stitch "Noor Sanctuary" design system
/// (`PROJE.md` Section 4).
abstract final class AppColors {
  // Brand greens
  /// Accessible primary green for text, icons, and filled buttons with white
  /// foreground (≈6.5:1 on white).
  static const Color primary = Color(0xFF006E01);

  /// Vibrant emerald focal accent. FILLS ONLY (progress rings, active dots,
  /// FAB, tinted badges). Never use as text on light surfaces.
  static const Color emerald = Color(0xFF13EC13);

  /// Hover / pressed shade of [emerald]. Fills only.
  static const Color emeraldDark = Color(0xFF0FA80F);

  static const Color sage = Color(0xFF8DA399);
  static const Color champagne = Color(0xFFF3E5AB);

  // Light palette
  static const Color lightBackground = Color(0xFFFCFDFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimary = primary;
  static const Color lightAccent = emerald;
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightMutedText = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFF1F5F9);
  static const Color lightIconWell = Color(0xFFF8FAFC);
  static const Color lightChampagneSurface = Color(0xFFFBF6E4);
  static const Color lightChampagneBorder = Color(0xFFF0E2B0);
  static const Color lightChampagneText = Color(0xFF6B4F00);

  // Dark palette
  static const Color darkBackground = Color(0xFF101810);
  static const Color darkCard = Color(0xFF1A241A);
  static const Color darkPrimary = emerald;
  static const Color darkAccent = emerald;
  static const Color darkText = Color(0xFFE8F5DF);
  static const Color darkMutedText = Color(0xFFB5CCC1);
  static const Color darkBorder = Color(0xFF2A362A);
  static const Color darkIconWell = Color(0xFF223022);
  static const Color darkChampagneSurface = Color(0xFF2E2A1A);
  static const Color darkChampagneBorder = Color(0xFF4A4226);
  static const Color darkChampagneText = Color(0xFFF3E5AB);
}

/// Custom semantic colors attached to [ThemeData.extensions].
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.background,
    required this.card,
    required this.accentOrnament,
    required this.mutedText,
    required this.border,
    required this.iconWell,
    required this.champagneSurface,
    required this.champagneBorder,
    required this.champagneText,
  });

  final Color background;
  final Color card;

  /// Emerald focal accent for rings, active borders, and dots.
  /// Do NOT use for body text on light surfaces.
  final Color accentOrnament;

  final Color mutedText;

  /// Ghost border for flat tiles (`slate-100`).
  final Color border;

  /// Circular icon container fill (`slate-50`).
  final Color iconWell;

  /// Champagne tones used for kerahat (disliked time) intervals.
  final Color champagneSurface;
  final Color champagneBorder;
  final Color champagneText;

  static const AppThemeColors light = AppThemeColors(
    background: AppColors.lightBackground,
    card: AppColors.lightCard,
    accentOrnament: AppColors.lightAccent,
    mutedText: AppColors.lightMutedText,
    border: AppColors.lightBorder,
    iconWell: AppColors.lightIconWell,
    champagneSurface: AppColors.lightChampagneSurface,
    champagneBorder: AppColors.lightChampagneBorder,
    champagneText: AppColors.lightChampagneText,
  );

  static const AppThemeColors dark = AppThemeColors(
    background: AppColors.darkBackground,
    card: AppColors.darkCard,
    accentOrnament: AppColors.darkAccent,
    mutedText: AppColors.darkMutedText,
    border: AppColors.darkBorder,
    iconWell: AppColors.darkIconWell,
    champagneSurface: AppColors.darkChampagneSurface,
    champagneBorder: AppColors.darkChampagneBorder,
    champagneText: AppColors.darkChampagneText,
  );

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? card,
    Color? accentOrnament,
    Color? mutedText,
    Color? border,
    Color? iconWell,
    Color? champagneSurface,
    Color? champagneBorder,
    Color? champagneText,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      card: card ?? this.card,
      accentOrnament: accentOrnament ?? this.accentOrnament,
      mutedText: mutedText ?? this.mutedText,
      border: border ?? this.border,
      iconWell: iconWell ?? this.iconWell,
      champagneSurface: champagneSurface ?? this.champagneSurface,
      champagneBorder: champagneBorder ?? this.champagneBorder,
      champagneText: champagneText ?? this.champagneText,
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
      border: Color.lerp(border, other.border, t)!,
      iconWell: Color.lerp(iconWell, other.iconWell, t)!,
      champagneSurface:
          Color.lerp(champagneSurface, other.champagneSurface, t)!,
      champagneBorder: Color.lerp(champagneBorder, other.champagneBorder, t)!,
      champagneText: Color.lerp(champagneText, other.champagneText, t)!,
    );
  }
}
