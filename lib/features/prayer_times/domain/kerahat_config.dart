/// Single source of truth for kerahat (makruh) time durations.
///
/// Based on T.C. Diyanet İşleri Başkanlığı Din İşleri Yüksek Kurulu guidance:
/// - After sunrise: ~40–50 minutes (standard midpoint: 45 minutes)
/// - Before Dhuhr (istiva/zawal): ~10 minutes
/// - Before Maghrib/sunset (isfirar): ~40–50 minutes (standard midpoint: 45 minutes)
class KerahatConfig {
  const KerahatConfig({
    this.afterSunriseMinutes,
    this.beforeDhuhrMinutes,
    this.beforeMaghribMinutes,
  });

  /// Production configuration aligned with Diyanet Din İşleri Yüksek Kurulu.
  static const KerahatConfig current = KerahatConfig(
    afterSunriseMinutes: 45,
    beforeDhuhrMinutes: 10,
    beforeMaghribMinutes: 45,
  );

  final int? afterSunriseMinutes;
  final int? beforeDhuhrMinutes;
  final int? beforeMaghribMinutes;

  bool get isEnabled =>
      afterSunriseMinutes != null &&
      beforeDhuhrMinutes != null &&
      beforeMaghribMinutes != null &&
      afterSunriseMinutes! > 0 &&
      beforeDhuhrMinutes! > 0 &&
      beforeMaghribMinutes! > 0;
}
