import 'package:flutter_test/flutter_test.dart';

import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';

void main() {
  group('PrayerCalculationMethod.defaultForCountry', () {
    test('selects turkiye for TR regardless of casing or whitespace', () {
      expect(
        PrayerCalculationMethod.defaultForCountry('TR'),
        PrayerCalculationMethod.turkiye,
      );
      expect(
        PrayerCalculationMethod.defaultForCountry(' tr '),
        PrayerCalculationMethod.turkiye,
      );
    });

    test('selects northAmerica (ISNA) for US and CA', () {
      expect(
        PrayerCalculationMethod.defaultForCountry('US'),
        PrayerCalculationMethod.northAmerica,
      );
      expect(
        PrayerCalculationMethod.defaultForCountry('ca'),
        PrayerCalculationMethod.northAmerica,
      );
    });

    test('selects muslimWorldLeague for all other or missing country codes',
        () {
      expect(
        PrayerCalculationMethod.defaultForCountry('GB'),
        PrayerCalculationMethod.muslimWorldLeague,
      );
      expect(
        PrayerCalculationMethod.defaultForCountry('SA'),
        PrayerCalculationMethod.muslimWorldLeague,
      );
      expect(
        PrayerCalculationMethod.defaultForCountry('NO'),
        PrayerCalculationMethod.muslimWorldLeague,
      );
      expect(
        PrayerCalculationMethod.defaultForCountry(''),
        PrayerCalculationMethod.muslimWorldLeague,
      );
      expect(
        PrayerCalculationMethod.defaultForCountry(null),
        PrayerCalculationMethod.muslimWorldLeague,
      );
    });
  });

  group('PrayerManualAdjustments', () {
    test('clamps out-of-range adjustments to [-30, +30]', () {
      final clamped = PrayerManualAdjustments.clamped(
        fajr: -45,
        sunrise: 45,
        dhuhr: -30,
        asr: 30,
        maghrib: 12,
        isha: -5,
      );

      expect(clamped.forPrayer(PrayerName.fajr), -30);
      expect(clamped.forPrayer(PrayerName.sunrise), 30);
      expect(clamped.forPrayer(PrayerName.dhuhr), -30);
      expect(clamped.forPrayer(PrayerName.asr), 30);
      expect(clamped.forPrayer(PrayerName.maghrib), 12);
      expect(clamped.forPrayer(PrayerName.isha), -5);
    });

    test('withAdjustment updates only the target prayer and clamps value', () {
      const initial = PrayerManualAdjustments(dhuhr: 5);
      final updated = initial.withAdjustment(PrayerName.maghrib, 99);

      expect(updated.forPrayer(PrayerName.dhuhr), 5);
      expect(updated.forPrayer(PrayerName.maghrib), 30);
      expect(updated.forPrayer(PrayerName.fajr), 0);
    });
  });

  group('PrayerCalculationSettings.effectiveMethod', () {
    test('uses country default when methodOverride is null', () {
      const settings = PrayerCalculationSettings();

      expect(
        settings.effectiveMethod(countryCode: 'TR'),
        PrayerCalculationMethod.turkiye,
      );
      expect(
        settings.effectiveMethod(countryCode: 'US'),
        PrayerCalculationMethod.northAmerica,
      );
      expect(
        settings.effectiveMethod(countryCode: 'DE'),
        PrayerCalculationMethod.muslimWorldLeague,
      );
    });

    test('prefers explicit methodOverride over country default', () {
      const settings = PrayerCalculationSettings(
        methodOverride: PrayerCalculationMethod.ummAlQura,
      );

      expect(
        settings.effectiveMethod(countryCode: 'TR'),
        PrayerCalculationMethod.ummAlQura,
      );
    });
  });
}
