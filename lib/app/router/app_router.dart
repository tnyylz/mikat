import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/features/calendar/presentation/holy_days_screen.dart';
import 'package:mikat/features/calendar/presentation/monthly_schedule_screen.dart';
import 'package:mikat/features/dhikr/presentation/dhikr_screen.dart';
import 'package:mikat/features/home/presentation/home_screen.dart';
import 'package:mikat/features/prayer_times/presentation/daily_prayer_times_screen.dart';
import 'package:mikat/features/qibla/presentation/qibla_screen.dart';
import 'package:mikat/features/quran/presentation/quran_screen.dart';
import 'package:mikat/features/quran/presentation/quran_surah_screen.dart';
import 'package:mikat/features/settings/presentation/privacy_policy_screen.dart';
import 'package:mikat/features/settings/presentation/settings_screen.dart';
import 'package:mikat/features/settings/presentation/sources_and_licenses_screen.dart';
import 'package:mikat/features/tools/presentation/tools_screen.dart';
import 'package:mikat/features/travel/presentation/travel_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Top-level route paths for the 5-tab application shell.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String homePrayerTimes = '/home/prayer-times';
  static const String qibla = '/qibla';
  static const String quran = '/quran';
  static const String tools = '/tools';
  static const String toolsDhikr = '/tools/dhikr';
  static const String toolsSchedule = '/tools/schedule';
  static const String toolsHolyDays = '/tools/holy-days';
  static const String toolsTravel = '/tools/travel';
  static const String settings = '/settings';
  static const String settingsPrivacy = '/settings/privacy';
  static const String settingsSources = '/settings/sources';

  static String quranSurah(int surahNumber, {int? ayahNumber}) =>
      ayahNumber == null
          ? '$quran/surah/$surahNumber'
          : '$quran/surah/$surahNumber?ayah=$ayahNumber';
}

/// Builds the [GoRouter] configured with a 5-tab stateful bottom navigation.
GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffoldShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'prayer-times',
                    builder: (context, state) =>
                        const DailyPrayerTimesScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.qibla,
                builder: (context, state) => const QiblaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quran,
                builder: (context, state) => const QuranScreen(),
                routes: [
                  GoRoute(
                    path: 'surah/:surahNumber',
                    builder: (context, state) {
                      final surahNumber = int.tryParse(
                            state.pathParameters['surahNumber'] ?? '',
                          ) ??
                          1;
                      final initialAyah = int.tryParse(
                        state.uri.queryParameters['ayah'] ?? '',
                      );
                      return QuranSurahScreen(
                        surahNumber: surahNumber,
                        initialAyahNumber: initialAyah,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tools,
                builder: (context, state) => const ToolsScreen(),
                routes: [
                  GoRoute(
                    path: 'dhikr',
                    builder: (context, state) => const DhikrScreen(),
                  ),
                  GoRoute(
                    path: 'schedule',
                    builder: (context, state) => const MonthlyScheduleScreen(),
                  ),
                  GoRoute(
                    path: 'holy-days',
                    builder: (context, state) => const HolyDaysScreen(),
                  ),
                  GoRoute(
                    path: 'travel',
                    builder: (context, state) => const TravelScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'privacy',
                    builder: (context, state) => const PrivacyPolicyScreen(),
                  ),
                  GoRoute(
                    path: 'sources',
                    builder: (context, state) =>
                        const SourcesAndLicensesScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Bottom navigation scaffold with glassmorphic floating pill bar.
class AppScaffoldShell extends StatelessWidget {
  const AppScaffoldShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          0,
          AppTokens.spaceLg,
          AppTokens.spaceSm,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppTokens.pillBorderRadius,
            boxShadow: AppTokens.softShadow,
          ),
          child: ClipRRect(
            borderRadius: AppTokens.pillBorderRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark
                      ? themeColors.card.withValues(alpha: 0.85)
                      : Colors.white.withValues(alpha: 0.82),
                  borderRadius: AppTokens.pillBorderRadius,
                  border: Border.all(
                    color: isDark
                        ? themeColors.border
                        : Colors.white.withValues(alpha: 0.65),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: (index) {
                    navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    );
                  },
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: l10n.navHome,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.explore_outlined),
                      selectedIcon: const Icon(Icons.explore),
                      label: l10n.navQibla,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.menu_book_outlined),
                      selectedIcon: const Icon(Icons.menu_book),
                      label: l10n.navQuran,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.grid_view_outlined),
                      selectedIcon: const Icon(Icons.grid_view),
                      label: l10n.navTools,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings),
                      label: l10n.navSettings,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});
