import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';

/// Persists and restores [PrayerCalculationSettings] via [PreferencesStorage].
class PrayerSettingsRepository {
  const PrayerSettingsRepository(this._storage);

  static const String settingsKey = 'prayer.calculation_settings';

  final PreferencesStorage _storage;

  PrayerCalculationSettings loadSettings() {
    final raw = _storage.getString(settingsKey);
    if (raw == null || raw.isEmpty) {
      return const PrayerCalculationSettings();
    }

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final methodRaw = map['methodOverride'] as String?;
      final asrRaw = map['asrJurisprudence'] as String?;
      final highLatRaw = map['highLatitudeStrategy'] as String?;
      final adjMap = map['adjustments'] as Map<String, dynamic>?;

      return PrayerCalculationSettings(
        methodOverride: _parseMethod(methodRaw),
        asrJurisprudence: asrRaw == AsrJurisprudence.hanafi.name
            ? AsrJurisprudence.hanafi
            : AsrJurisprudence.standard,
        highLatitudeStrategy: _parseHighLatitude(highLatRaw),
        adjustments: PrayerManualAdjustments.clamped(
          fajr: (adjMap?['fajr'] as num?)?.toInt() ?? 0,
          sunrise: (adjMap?['sunrise'] as num?)?.toInt() ?? 0,
          dhuhr: (adjMap?['dhuhr'] as num?)?.toInt() ?? 0,
          asr: (adjMap?['asr'] as num?)?.toInt() ?? 0,
          maghrib: (adjMap?['maghrib'] as num?)?.toInt() ?? 0,
          isha: (adjMap?['isha'] as num?)?.toInt() ?? 0,
        ),
      );
    } on FormatException {
      return const PrayerCalculationSettings();
    } on TypeError {
      return const PrayerCalculationSettings();
    }
  }

  Future<void> saveSettings(PrayerCalculationSettings settings) async {
    final encoded = jsonEncode(<String, dynamic>{
      'methodOverride': settings.methodOverride?.name,
      'asrJurisprudence': settings.asrJurisprudence.name,
      'highLatitudeStrategy': settings.highLatitudeStrategy.name,
      'adjustments': <String, int>{
        'fajr': settings.adjustments.fajr,
        'sunrise': settings.adjustments.sunrise,
        'dhuhr': settings.adjustments.dhuhr,
        'asr': settings.adjustments.asr,
        'maghrib': settings.adjustments.maghrib,
        'isha': settings.adjustments.isha,
      },
    });
    await _storage.setString(settingsKey, encoded);
  }

  PrayerCalculationMethod? _parseMethod(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final method in PrayerCalculationMethod.values) {
      if (method.name == raw) return method;
    }
    return null;
  }

  HighLatitudeStrategy _parseHighLatitude(String? raw) {
    for (final strategy in HighLatitudeStrategy.values) {
      if (strategy.name == raw) return strategy;
    }
    return HighLatitudeStrategy.recommended;
  }
}

final prayerSettingsRepositoryProvider = Provider<PrayerSettingsRepository>(
  (ref) => PrayerSettingsRepository(ref.watch(preferencesStorageProvider)),
);
