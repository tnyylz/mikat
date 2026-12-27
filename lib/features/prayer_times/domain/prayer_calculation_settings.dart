import 'prayer_name.dart';

/// Supported astronomical calculation methods matching `adhan_dart` presets.
enum PrayerCalculationMethod {
  turkiye,
  muslimWorldLeague,
  northAmerica,
  ummAlQura,
  egyptian,
  karachi,
  dubai,
  kuwait,
  qatar,
  singapore;

  /// Selects the default calculation method for a given ISO 3166-1 alpha-2
  /// country code per `PROJE.md` (Section 2.2):
  /// - Turkey (`TR`) -> `turkiye` (approximate Diyanet method)
  /// - North America (`US`, `CA`) -> `northAmerica` (ISNA)
  /// - Everywhere else / unknown -> `muslimWorldLeague`
  static PrayerCalculationMethod defaultForCountry(String? countryCode) {
    final normalized = countryCode?.trim().toUpperCase();
    if (normalized == 'TR') {
      return PrayerCalculationMethod.turkiye;
    }
    if (normalized == 'US' || normalized == 'CA') {
      return PrayerCalculationMethod.northAmerica;
    }
    return PrayerCalculationMethod.muslimWorldLeague;
  }
}

/// Juristic school used for calculating Asr prayer time.
enum AsrJurisprudence {
  standard,
  hanafi,
}

/// Strategy used for Fajr/Isha calculation at high latitudes.
enum HighLatitudeStrategy {
  recommended,
  middleOfTheNight,
  seventhOfTheNight,
  twilightAngle,
}

/// Per-prayer manual minute offsets, strictly clamped to `[-30, +30]`.
class PrayerManualAdjustments {
  const PrayerManualAdjustments({
    this.fajr = 0,
    this.sunrise = 0,
    this.dhuhr = 0,
    this.asr = 0,
    this.maghrib = 0,
    this.isha = 0,
  });

  /// Constructs adjustments while clamping each value to `[minMinutes, maxMinutes]`.
  factory PrayerManualAdjustments.clamped({
    int fajr = 0,
    int sunrise = 0,
    int dhuhr = 0,
    int asr = 0,
    int maghrib = 0,
    int isha = 0,
  }) {
    return PrayerManualAdjustments(
      fajr: clampMinutes(fajr),
      sunrise: clampMinutes(sunrise),
      dhuhr: clampMinutes(dhuhr),
      asr: clampMinutes(asr),
      maghrib: clampMinutes(maghrib),
      isha: clampMinutes(isha),
    );
  }

  static const int minMinutes = -30;
  static const int maxMinutes = 30;

  final int fajr;
  final int sunrise;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final int isha;

  static int clampMinutes(int minutes) {
    return minutes.clamp(minMinutes, maxMinutes);
  }

  int forPrayer(PrayerName prayer) {
    switch (prayer) {
      case PrayerName.fajr:
        return fajr;
      case PrayerName.sunrise:
        return sunrise;
      case PrayerName.dhuhr:
        return dhuhr;
      case PrayerName.asr:
        return asr;
      case PrayerName.maghrib:
        return maghrib;
      case PrayerName.isha:
        return isha;
    }
  }

  PrayerManualAdjustments withAdjustment(PrayerName prayer, int minutes) {
    final clamped = clampMinutes(minutes);
    switch (prayer) {
      case PrayerName.fajr:
        return PrayerManualAdjustments(
          fajr: clamped,
          sunrise: sunrise,
          dhuhr: dhuhr,
          asr: asr,
          maghrib: maghrib,
          isha: isha,
        );
      case PrayerName.sunrise:
        return PrayerManualAdjustments(
          fajr: fajr,
          sunrise: clamped,
          dhuhr: dhuhr,
          asr: asr,
          maghrib: maghrib,
          isha: isha,
        );
      case PrayerName.dhuhr:
        return PrayerManualAdjustments(
          fajr: fajr,
          sunrise: sunrise,
          dhuhr: clamped,
          asr: asr,
          maghrib: maghrib,
          isha: isha,
        );
      case PrayerName.asr:
        return PrayerManualAdjustments(
          fajr: fajr,
          sunrise: sunrise,
          dhuhr: dhuhr,
          asr: clamped,
          maghrib: maghrib,
          isha: isha,
        );
      case PrayerName.maghrib:
        return PrayerManualAdjustments(
          fajr: fajr,
          sunrise: sunrise,
          dhuhr: dhuhr,
          asr: asr,
          maghrib: clamped,
          isha: isha,
        );
      case PrayerName.isha:
        return PrayerManualAdjustments(
          fajr: fajr,
          sunrise: sunrise,
          dhuhr: dhuhr,
          asr: asr,
          maghrib: maghrib,
          isha: clamped,
        );
    }
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PrayerManualAdjustments &&
            other.fajr == fajr &&
            other.sunrise == sunrise &&
            other.dhuhr == dhuhr &&
            other.asr == asr &&
            other.maghrib == maghrib &&
            other.isha == isha);
  }

  @override
  int get hashCode => Object.hash(fajr, sunrise, dhuhr, asr, maghrib, isha);
}

/// Complete prayer calculation configuration.
class PrayerCalculationSettings {
  const PrayerCalculationSettings({
    this.methodOverride,
    this.asrJurisprudence = AsrJurisprudence.standard,
    this.highLatitudeStrategy = HighLatitudeStrategy.recommended,
    this.adjustments = const PrayerManualAdjustments(),
  });

  /// Optional explicit calculation method. When `null`, automatic country-based
  /// selection is used via [effectiveMethod].
  final PrayerCalculationMethod? methodOverride;
  final AsrJurisprudence asrJurisprudence;
  final HighLatitudeStrategy highLatitudeStrategy;
  final PrayerManualAdjustments adjustments;

  PrayerCalculationMethod effectiveMethod({String? countryCode}) {
    return methodOverride ??
        PrayerCalculationMethod.defaultForCountry(countryCode);
  }

  PrayerCalculationSettings copyWith({
    PrayerCalculationMethod? methodOverride,
    bool clearMethodOverride = false,
    AsrJurisprudence? asrJurisprudence,
    HighLatitudeStrategy? highLatitudeStrategy,
    PrayerManualAdjustments? adjustments,
  }) {
    return PrayerCalculationSettings(
      methodOverride:
          clearMethodOverride ? null : (methodOverride ?? this.methodOverride),
      asrJurisprudence: asrJurisprudence ?? this.asrJurisprudence,
      highLatitudeStrategy: highLatitudeStrategy ?? this.highLatitudeStrategy,
      adjustments: adjustments ?? this.adjustments,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PrayerCalculationSettings &&
            other.methodOverride == methodOverride &&
            other.asrJurisprudence == asrJurisprudence &&
            other.highLatitudeStrategy == highLatitudeStrategy &&
            other.adjustments == adjustments);
  }

  @override
  int get hashCode => Object.hash(
        methodOverride,
        asrJurisprudence,
        highLatitudeStrategy,
        adjustments,
      );
}
