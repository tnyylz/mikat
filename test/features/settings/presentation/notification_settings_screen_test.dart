import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/notification/notification_planner.dart';
import 'package:mikat/core/services/notification/notification_repository.dart';
import 'package:mikat/core/services/notification/notification_service.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/settings/presentation/notification_settings_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

class _FakeLocalNotificationService implements LocalNotificationService {
  _FakeLocalNotificationService({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  bool notificationsGranted;
  bool exactAlarmsGranted;
  List<ScheduledNotificationItem> lastScheduled = const [];
  int cancelCount = 0;

  @override
  Future<void> initialize({
    void Function(String? payload)? onNotificationTap,
  }) async {}

  @override
  Future<NotificationPermissionState> checkPermissions() async {
    return NotificationPermissionState(
      notificationsGranted: notificationsGranted,
      exactAlarmsGranted: exactAlarmsGranted,
    );
  }

  @override
  Future<NotificationPermissionState> requestPermissions() async {
    notificationsGranted = true;
    exactAlarmsGranted = true;
    return checkPermissions();
  }

  @override
  Future<void> replaceScheduledNotifications({
    required List<ScheduledNotificationItem> items,
    required NotificationMessageBuilder messageBuilder,
    required bool useExactAlarms,
  }) async {
    lastScheduled = items;
  }

  @override
  Future<void> cancelAll() async {
    cancelCount++;
  }
}

const UserLocation _istanbul = UserLocation(
  cityName: 'Istanbul',
  country: 'Turkey',
  countryCode: 'TR',
  latitude: 41.0082,
  longitude: 28.9784,
  timeZoneId: 'Europe/Istanbul',
  source: LocationSource.manual,
);

void main() {
  testWidgets(
      'NotificationSettingsScreen shows permission impact when denied and reschedules on grant/change',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();
    final fakeNotifications = _FakeLocalNotificationService(
      notificationsGranted: false,
      exactAlarmsGranted: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          localNotificationServiceProvider.overrideWithValue(fakeNotifications),
          clockProvider.overrideWithValue(
            () => DateTime.utc(2026, 4, 15, 0, 0, 0),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const NotificationSettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('notif_denied_notice')), findsOneWidget);
    expect(
      find.byKey(const Key('notif_request_permissions_button')),
      findsOneWidget,
    );

    // Grant permissions -> notice updates and 7-day schedule is created.
    await tester.tap(find.byKey(const Key('notif_request_permissions_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('notif_all_granted_notice')), findsOneWidget);
    expect(fakeNotifications.lastScheduled, isNotEmpty);

    // Toggle sunrise on and select 15 min before for Fajr.
    await tester.scrollUntilVisible(
      find.byKey(const Key('notif_switch_sunrise')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notif_switch_sunrise')));
    await tester.pumpAndSettle();

    expect(
      fakeNotifications.lastScheduled.any((i) => i.prayer == PrayerName.sunrise),
      isTrue,
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('notif_offset_fajr_15')),
      -150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notif_offset_fajr_15')));
    await tester.pumpAndSettle();

    final repo = NotificationRepository(PreferencesStorage(prefs));
    expect(repo.loadSettings().ruleFor(PrayerName.sunrise).enabled, isTrue);
    expect(repo.loadSettings().ruleFor(PrayerName.fajr).offset.minutes, 15);
  });

  testWidgets(
      'NotificationSettingsScreen warns when exact alarm permission is missing',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeNotifications = _FakeLocalNotificationService(
      notificationsGranted: true,
      exactAlarmsGranted: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          localNotificationServiceProvider.overrideWithValue(fakeNotifications),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const NotificationSettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('exact_alarm_denied_notice')), findsOneWidget);
  });
}
