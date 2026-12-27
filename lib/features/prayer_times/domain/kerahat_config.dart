/// Single source of truth for kerahat (makruh) time durations.
///
/// Per `PROJE.md` (Section 2.13) and `AGENTS.md`, durations MUST be verified
/// from an official Diyanet source before enabling. Until verified, all values
/// remain `null`, [isEnabled] is `false`, and the UI hides kerahat indicators
/// completely.
class KerahatConfig {
  const KerahatConfig({
    this.afterSunriseMinutes,
    this.beforeDhuhrMinutes,
    this.beforeMaghribMinutes,
  });

  /// Production configuration (currently disabled / unverified).
  /// TODO(pre-release): Populate verified Diyanet durations before launch.
  static const KerahatConfig current = KerahatConfig(
    afterSunriseMinutes: null,
    beforeDhuhrMinutes: null,
    beforeMaghribMinutes: null,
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
