import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';
import 'package:mikat/features/quran/domain/quran_models.dart';
import 'package:mikat/features/quran/presentation/quran_controller.dart';
import 'package:mikat/features/settings/data/settings_repository.dart';

void main() {
  testWidgets(
      'navigates across Home, Quran, Learn, Profile and + Quick Actions', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'en',
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          quranSummariesProvider.overrideWith(
            (ref) async => const [
              QuranSurahSummary(
                number: 1,
                nameArabic: 'الفاتحة',
                nameTr: 'Fatiha',
                nameEn: 'Al-Fatihah',
                ayahCount: 7,
              ),
            ],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('nav_tab_home')), findsOneWidget);
    expect(find.byKey(const Key('nav_tab_quran')), findsOneWidget);
    expect(find.byKey(const Key('nav_quick_actions_button')), findsOneWidget);
    expect(find.byKey(const Key('nav_tab_learn')), findsOneWidget);
    expect(find.byKey(const Key('nav_tab_profile')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_quran')));
    await tester.pumpAndSettle();
    expect(find.text('Al-Fatihah'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_learn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('learn_empty_state')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_open_settings_tile')));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    // Return to Profile tab and open + Quick Actions -> Tools.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_quick_actions_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quick_actions_sheet')), findsOneWidget);

    await tester.tap(find.byKey(const Key('quick_action_tools')));
    await tester.pumpAndSettle();
    expect(find.text('Dhikr Counter'), findsOneWidget);
    expect(find.text('Monthly Schedule'), findsOneWidget);
    expect(find.text('Holy Days'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);
  });

  testWidgets('switches language live and persists selection', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'en',
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          quranSummariesProvider.overrideWith(
            (ref) async => const [
              QuranSurahSummary(
                number: 1,
                nameArabic: 'الفاتحة',
                nameTr: 'Fatiha',
                nameEn: 'Al-Fatihah',
                ayahCount: 7,
              ),
            ],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_open_settings_tile')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('language_option_tr')));
    await tester.tap(find.byKey(const Key('language_option_tr')));
    await tester.pumpAndSettle();

    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text("Kur'an"), findsOneWidget);
    expect(find.text('Öğren'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(prefs.getString(SettingsRepository.languageKey), 'tr');

    await tester.ensureVisible(find.byKey(const Key('language_option_en')));
    await tester.tap(find.byKey(const Key('language_option_en')));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Quran'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(prefs.getString(SettingsRepository.languageKey), 'en');
  });

  testWidgets('switches theme brightness live and persists across rebuild', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'en',
      SettingsRepository.themeKey: 'light',
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          quranSummariesProvider.overrideWith(
            (ref) async => const [
              QuranSurahSummary(
                number: 1,
                nameArabic: 'الفاتحة',
                nameTr: 'Fatiha',
                nameEn: 'Al-Fatihah',
                ayahCount: 7,
              ),
            ],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(AppScaffoldShell))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_open_settings_tile')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('theme_option_dark')));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(AppScaffoldShell))).brightness,
      Brightness.dark,
    );
    expect(prefs.getString(SettingsRepository.themeKey), 'dark');

    // Rebuild with a fresh ProviderScope to verify persisted preference loads.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('restarted_scope'),
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          quranSummariesProvider.overrideWith(
            (ref) async => const [
              QuranSurahSummary(
                number: 1,
                nameArabic: 'الفاتحة',
                nameTr: 'Fatiha',
                nameEn: 'Al-Fatihah',
                ayahCount: 7,
              ),
            ],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(AppScaffoldShell))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_open_settings_tile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('theme_option_light')));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(AppScaffoldShell))).brightness,
      Brightness.light,
    );
    expect(prefs.getString(SettingsRepository.themeKey), 'light');
  });
}
