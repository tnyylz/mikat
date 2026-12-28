import 'dart:convert';

import 'package:mikat/features/prayer_times/domain/prayer_name.dart';

/// Lead-time offset for a prayer notification.
enum NotificationTimingOffset {
  onTime(0),
  fifteenMinutesBefore(15),
  thirtyMinutesBefore(30);

  const NotificationTimingOffset(this.minutes);

  final int minutes;

  static NotificationTimingOffset fromMinutes(int? raw) {
    for (final value in NotificationTimingOffset.values) {
      if (value.minutes == raw) return value;
    }
    return NotificationTimingOffset.onTime;
  }
}

/// Per-prayer notification rule.
class PrayerNotificationRule {
  const PrayerNotificationRule({
    required this.enabled,
    this.offset = NotificationTimingOffset.onTime,
  });

  final bool enabled;
  final NotificationTimingOffset offset;

  PrayerNotificationRule copyWith({
    bool? enabled,
    NotificationTimingOffset? offset,
  }) {
    return PrayerNotificationRule(
      enabled: enabled ?? this.enabled,
      offset: offset ?? this.offset,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PrayerNotificationRule &&
            other.enabled == enabled &&
            other.offset == offset);
  }

  @override
  int get hashCode => Object.hash(enabled, offset);
}

/// Friday reminder configuration (default: 60 minutes before Dhuhr).
class FridayReminderSettings {
  const FridayReminderSettings({
    this.enabled = true,
    this.minutesBeforeDhuhr = defaultMinutesBeforeDhuhr,
  });

  static const int defaultMinutesBeforeDhuhr = 60;
  static const List<int> supportedMinuteOptions = <int>[30, 45, 60, 90, 120];

  final bool enabled;
  final int minutesBeforeDhuhr;

  FridayReminderSettings copyWith({
    bool? enabled,
    int? minutesBeforeDhuhr,
  }) {
    return FridayReminderSettings(
      enabled: enabled ?? this.enabled,
      minutesBeforeDhuhr: minutesBeforeDhuhr ?? this.minutesBeforeDhuhr,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is FridayReminderSettings &&
            other.enabled == enabled &&
            other.minutesBeforeDhuhr == minutesBeforeDhuhr);
  }

  @override
  int get hashCode => Object.hash(enabled, minutesBeforeDhuhr);
}

/// Complete notification preferences (`PROJE.md` Sections 2.3, 2.11, and 2.12).
class NotificationSettings {
  NotificationSettings({
    Map<PrayerName, PrayerNotificationRule>? rules,
    this.fridayReminder = const FridayReminderSettings(),
    this.ramadanRemindersEnabled = true,
    this.lockScreenVerseEnabled = false,
  }) : rules = Map<PrayerName, PrayerNotificationRule>.unmodifiable(
          rules ?? defaultRules(),
        );

  static Map<PrayerName, PrayerNotificationRule> defaultRules() {
    return <PrayerName, PrayerNotificationRule>{
      PrayerName.fajr: const PrayerNotificationRule(enabled: true),
      // Sunrise notification is disabled by default per PROJE.md Section 2.2.
      PrayerName.sunrise: const PrayerNotificationRule(enabled: false),
      PrayerName.dhuhr: const PrayerNotificationRule(enabled: true),
      PrayerName.asr: const PrayerNotificationRule(enabled: true),
      PrayerName.maghrib: const PrayerNotificationRule(enabled: true),
      PrayerName.isha: const PrayerNotificationRule(enabled: true),
    };
  }

  static NotificationSettings tryParseJsonString(String? raw) {
    if (raw == null || raw.isEmpty) {
      return NotificationSettings();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final defaults = defaultRules();
      final rulesJson = map['rules'] as Map<String, dynamic>?;
      final parsedRules = <PrayerName, PrayerNotificationRule>{};

      for (final prayer in PrayerName.values) {
        final entry = rulesJson?[prayer.name] as Map<String, dynamic>?;
        final fallback = defaults[prayer]!;
        if (entry == null) {
          parsedRules[prayer] = fallback;
        } else {
          parsedRules[prayer] = PrayerNotificationRule(
            enabled: (entry['enabled'] as bool?) ?? fallback.enabled,
            offset: NotificationTimingOffset.fromMinutes(
              (entry['offsetMinutes'] as num?)?.toInt(),
            ),
          );
        }
      }

      final fridayJson = map['fridayReminder'] as Map<String, dynamic>?;
      final fridayEnabled = (fridayJson?['enabled'] as bool?) ?? true;
      final fridayMinutes =
          (fridayJson?['minutesBeforeDhuhr'] as num?)?.toInt() ??
              FridayReminderSettings.defaultMinutesBeforeDhuhr;
      final ramadanRemindersEnabled =
          (map['ramadanRemindersEnabled'] as bool?) ?? true;
      final lockScreenVerseEnabled =
          (map['lockScreenVerseEnabled'] as bool?) ?? false;

      return NotificationSettings(
        rules: parsedRules,
        fridayReminder: FridayReminderSettings(
          enabled: fridayEnabled,
          minutesBeforeDhuhr: fridayMinutes.clamp(15, 180),
        ),
        ramadanRemindersEnabled: ramadanRemindersEnabled,
        lockScreenVerseEnabled: lockScreenVerseEnabled,
      );
    } on FormatException {
      return NotificationSettings();
    } on TypeError {
      return NotificationSettings();
    }
  }

  final Map<PrayerName, PrayerNotificationRule> rules;
  final FridayReminderSettings fridayReminder;
  final bool ramadanRemindersEnabled;
  final bool lockScreenVerseEnabled;

  PrayerNotificationRule ruleFor(PrayerName prayer) {
    return rules[prayer] ??
        PrayerNotificationRule(enabled: prayer != PrayerName.sunrise);
  }

  NotificationSettings withRule(
    PrayerName prayer,
    PrayerNotificationRule rule,
  ) {
    final updated = Map<PrayerName, PrayerNotificationRule>.from(rules);
    updated[prayer] = rule;
    return NotificationSettings(
      rules: updated,
      fridayReminder: fridayReminder,
      ramadanRemindersEnabled: ramadanRemindersEnabled,
      lockScreenVerseEnabled: lockScreenVerseEnabled,
    );
  }

  NotificationSettings withFridayReminder(FridayReminderSettings reminder) {
    return NotificationSettings(
      rules: rules,
      fridayReminder: reminder,
      ramadanRemindersEnabled: ramadanRemindersEnabled,
      lockScreenVerseEnabled: lockScreenVerseEnabled,
    );
  }

  NotificationSettings withRamadanRemindersEnabled(bool enabled) {
    return NotificationSettings(
      rules: rules,
      fridayReminder: fridayReminder,
      ramadanRemindersEnabled: enabled,
      lockScreenVerseEnabled: lockScreenVerseEnabled,
    );
  }

  NotificationSettings withLockScreenVerseEnabled(bool enabled) {
    return NotificationSettings(
      rules: rules,
      fridayReminder: fridayReminder,
      ramadanRemindersEnabled: ramadanRemindersEnabled,
      lockScreenVerseEnabled: enabled,
    );
  }

  String toJsonString() {
    return jsonEncode(<String, dynamic>{
      'rules': <String, dynamic>{
        for (final prayer in PrayerName.values)
          prayer.name: <String, dynamic>{
            'enabled': ruleFor(prayer).enabled,
            'offsetMinutes': ruleFor(prayer).offset.minutes,
          },
      },
      'fridayReminder': <String, dynamic>{
        'enabled': fridayReminder.enabled,
        'minutesBeforeDhuhr': fridayReminder.minutesBeforeDhuhr,
      },
      'ramadanRemindersEnabled': ramadanRemindersEnabled,
      'lockScreenVerseEnabled': lockScreenVerseEnabled,
    });
  }
}
