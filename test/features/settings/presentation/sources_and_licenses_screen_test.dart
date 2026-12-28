import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/core/services/ads/ad_consent_service.dart';
import 'package:mikat/core/services/ads/mikat_banner_ad.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';
import 'package:mikat/features/settings/data/settings_repository.dart';
import 'package:mikat/features/settings/presentation/settings_screen.dart';
import 'package:mikat/features/settings/presentation/sources_and_licenses_screen.dart';

class _NoopAdConsentService implements AdConsentService {
  @override
  Future<AdConsentStatus> currentStatus() async => const AdConsentStatus();

  @override
  Future<AdConsentStatus> gatherConsentAndInitializeAds() async =>
      const AdConsentStatus();

  @override
  Future<AdConsentStatus> showPrivacyOptionsForm() async =>
      const AdConsentStatus();
}

void main() {
  testWidgets(
      'Settings navigates to SourcesAndLicensesScreen and opens LicensePage', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          adConsentServiceProvider.overrideWithValue(_NoopAdConsentService()),
          adsEnabledProvider.overrideWithValue(false),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_open_settings_tile')));
    await tester.pumpAndSettle();

    final settingsScrollable = find.descendant(
      of: find.byType(SettingsScreen),
      matching: find.byType(Scrollable),
    );
    final sourcesTile = find.byKey(const Key('settings_sources_licenses_tile'));
    await tester.scrollUntilVisible(
      sourcesTile,
      300,
      scrollable: settingsScrollable,
    );
    await tester.pumpAndSettle();

    expect(sourcesTile, findsOneWidget);
    await tester.tap(sourcesTile);
    await tester.pumpAndSettle();

    expect(find.byType(SourcesAndLicensesScreen), findsOneWidget);
    expect(find.text('Şehir Veritabanı (GeoNames)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('İletişim'),
      200,
      scrollable: find.descendant(
        of: find.byType(SourcesAndLicensesScreen),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Abdest ve Namaz Rehberi'), findsOneWidget);
    expect(find.text('İletişim'), findsOneWidget);

    final licensesButton =
        find.byKey(const Key('sources_open_licenses_button'));
    await tester.scrollUntilVisible(
      licensesButton,
      300,
      scrollable: find.descendant(
        of: find.byType(SourcesAndLicensesScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(licensesButton);
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
  });
}
