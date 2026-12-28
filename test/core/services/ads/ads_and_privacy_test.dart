import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/ads/ad_consent_service.dart';
import 'package:mikat/core/services/ads/ad_constants.dart';
import 'package:mikat/core/services/ads/mikat_banner_ad.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/dhikr/presentation/dhikr_screen.dart';
import 'package:mikat/features/home/presentation/home_screen.dart';
import 'package:mikat/features/learn/presentation/learn_screen.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';
import 'package:mikat/features/profile/presentation/profile_screen.dart';
import 'package:mikat/features/qibla/presentation/qibla_screen.dart';
import 'package:mikat/features/quran/domain/quran_models.dart';
import 'package:mikat/features/quran/presentation/quran_controller.dart';
import 'package:mikat/features/quran/presentation/quran_screen.dart';
import 'package:mikat/features/settings/data/settings_repository.dart';
import 'package:mikat/features/settings/presentation/privacy_policy_screen.dart';
import 'package:mikat/features/settings/presentation/settings_screen.dart';
import 'package:mikat/features/tools/presentation/tools_screen.dart';
import 'package:mikat/features/travel/presentation/travel_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';
import 'package:mikat/l10n/locale_resolution.dart';

class _FakeAdConsentService implements AdConsentService {
  int initCalls = 0;
  int privacyFormCalls = 0;
  AdConsentStatus status = const AdConsentStatus(
    canRequestAds: false,
    privacyOptionsRequired: true,
    isInitialized: true,
  );

  @override
  Future<AdConsentStatus> currentStatus() async => status;

  @override
  Future<AdConsentStatus> gatherConsentAndInitializeAds() async {
    initCalls += 1;
    return status;
  }

  @override
  Future<AdConsentStatus> showPrivacyOptionsForm() async {
    privacyFormCalls += 1;
    status = const AdConsentStatus(
      canRequestAds: true,
      privacyOptionsRequired: true,
      isInitialized: true,
    );
    return status;
  }
}

void main() {
  test('AdConstants uses official Google test identifiers only', () {
    expect(
      AdConstants.testAndroidAppId,
      'ca-app-pub-3940256099942544~3347511713',
    );
    expect(
      AdConstants.testAndroidBannerUnitId,
      'ca-app-pub-3940256099942544/6300978111',
    );
  });

  testWidgets(
      'MikatBannerAd is placed only on Home and Tools and consent flows work in Settings',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final fakeConsent = _FakeAdConsentService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          adConsentServiceProvider.overrideWithValue(fakeConsent),
          adsEnabledProvider.overrideWithValue(false),
          quranSummariesProvider.overrideWith(
            (ref) async => const <QuranSurahSummary>[],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(fakeConsent.initCalls, 1);

    // Strictly HomeScreen and ToolsScreen contain MikatBannerAd.
    expect(
      find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(MikatBannerAd),
      ),
      findsOneWidget,
    );

    // Open Qibla via + Quick Actions -> zero ads.
    await tester.tap(find.byKey(const Key('nav_quick_actions_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quick_action_qibla')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(QiblaScreen),
        matching: find.byType(MikatBannerAd),
      ),
      findsNothing,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Open Tools via + Quick Actions -> 1 banner ad.
    await tester.tap(find.byKey(const Key('nav_quick_actions_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quick_action_tools')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ToolsScreen),
        matching: find.byType(MikatBannerAd),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_tab_quran')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(QuranScreen),
        matching: find.byType(MikatBannerAd),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('nav_tab_learn')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(LearnScreen),
        matching: find.byType(MikatBannerAd),
      ),
      findsNothing,
    );

    // Navigate to Profile -> Settings and test Privacy Policy + Ad Consent.
    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(MikatBannerAd),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('profile_open_settings_tile')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(MikatBannerAd),
      ),
      findsNothing,
    );

    final settingsScrollable = find.descendant(
      of: find.byType(SettingsScreen),
      matching: find.byType(Scrollable),
    );
    final consentTile = find.byKey(const Key('settings_ad_consent_tile'));
    await tester.scrollUntilVisible(
      consentTile,
      300,
      scrollable: settingsScrollable,
    );
    await tester.pumpAndSettle();

    expect(consentTile, findsOneWidget);
    await tester.tap(consentTile);
    await tester.pumpAndSettle();
    expect(fakeConsent.privacyFormCalls, 1);
    expect(find.text('Gizlilik tercihleri güncellendi.'), findsOneWidget);

    final privacyTile = find.byKey(const Key('settings_privacy_policy_tile'));
    expect(privacyTile, findsOneWidget);
    await tester.tap(privacyTile);
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.text('Cihaz İçi ve İnternetsiz Çalışma'), findsOneWidget);
    expect(find.text('Reklamlar ve Onay (AdMob & UMP)'), findsOneWidget);
  });

  testWidgets('DhikrScreen and TravelScreen do not contain MikatBannerAd', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          adsEnabledProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          supportedLocales: supportedAppLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Column(
            children: [
              Expanded(child: DhikrScreen()),
              Expanded(child: TravelScreen()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MikatBannerAd), findsNothing);
  });
}
