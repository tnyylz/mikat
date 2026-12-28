import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/features/calendar/presentation/holy_days_screen.dart';
import 'package:mikat/features/calendar/presentation/monthly_schedule_screen.dart';
import 'package:mikat/features/dhikr/presentation/dhikr_screen.dart';
import 'package:mikat/features/home/presentation/home_screen.dart';
import 'package:mikat/features/learn/presentation/learn_screen.dart';
import 'package:mikat/features/mosques/presentation/mosque_finder_screen.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';
import 'package:mikat/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mikat/features/prayer_times/presentation/daily_prayer_times_screen.dart';
import 'package:mikat/features/profile/presentation/profile_screen.dart';
import 'package:mikat/features/qibla/presentation/qibla_screen.dart';
import 'package:mikat/features/quran/presentation/quran_screen.dart';
import 'package:mikat/features/quran/presentation/quran_surah_screen.dart';
import 'package:mikat/features/settings/presentation/privacy_policy_screen.dart';
import 'package:mikat/features/settings/presentation/settings_screen.dart';
import 'package:mikat/features/settings/presentation/sources_and_licenses_screen.dart';
import 'package:mikat/features/tools/presentation/tools_screen.dart';
import 'package:mikat/features/travel/presentation/travel_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Application route constants for shell tabs, quick actions, and sub-screens.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';

  static const String home = '/home';
  static const String homePrayerTimes = '/home/prayer-times';

  static const String quran = '/quran';
  static const String learn = '/learn';

  static const String profile = '/profile';
  static const String profileSettings = '/profile/settings';
  static const String settingsPrivacy = '/profile/settings/privacy';
  static const String settingsSources = '/profile/settings/sources';

  static const String qibla = '/qibla';
  static const String mosques = '/mosques';
  static const String tools = '/tools';
  static const String toolsDhikr = '/tools/dhikr';
  static const String toolsSchedule = '/tools/schedule';
  static const String toolsHolyDays = '/tools/holy-days';
  static const String toolsTravel = '/tools/travel';

  static String quranSurah(int surahNumber, {int? ayahNumber}) =>
      ayahNumber == null
          ? '$quran/surah/$surahNumber'
          : '$quran/surah/$surahNumber?ayah=$ayahNumber';
}

/// Builds the [GoRouter] configured with Home, Quran, + Quick Actions, Learn,
/// and Profile navigation.
GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.qibla,
        builder: (context, state) => const QiblaScreen(),
      ),
      GoRoute(
        path: AppRoutes.mosques,
        builder: (context, state) => const MosqueFinderScreen(),
      ),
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
                path: AppRoutes.learn,
                builder: (context, state) => const LearnScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsScreen(),
                    routes: [
                      GoRoute(
                        path: 'privacy',
                        builder: (context, state) =>
                            const PrivacyPolicyScreen(),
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
      ),
    ],
  );
}

/// Bottom navigation scaffold featuring the Stitch glassmorphic floating pill
/// bar with centered `+` Quick Actions launcher.
class AppScaffoldShell extends StatelessWidget {
  const AppScaffoldShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _openQuickActionsSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    final actions = <({
      Key key,
      IconData icon,
      String title,
      String route,
    })>[
      (
        key: const Key('quick_action_qibla'),
        icon: Icons.explore_outlined,
        title: l10n.navQibla,
        route: AppRoutes.qibla,
      ),
      (
        key: const Key('quick_action_mosques'),
        icon: Icons.mosque_outlined,
        title: l10n.mosquesTitle,
        route: AppRoutes.mosques,
      ),
      (
        key: const Key('quick_action_dhikr'),
        icon: Icons.touch_app_outlined,
        title: l10n.toolsDhikr,
        route: AppRoutes.toolsDhikr,
      ),
      (
        key: const Key('quick_action_schedule'),
        icon: Icons.calendar_month_outlined,
        title: l10n.toolsMonthlySchedule,
        route: AppRoutes.toolsSchedule,
      ),
      (
        key: const Key('quick_action_holy_days'),
        icon: Icons.event_outlined,
        title: l10n.toolsHolyDays,
        route: AppRoutes.toolsHolyDays,
      ),
      (
        key: const Key('quick_action_travel'),
        icon: Icons.luggage_outlined,
        title: l10n.toolsTravel,
        route: AppRoutes.toolsTravel,
      ),
      (
        key: const Key('quick_action_tools'),
        icon: Icons.grid_view_outlined,
        title: l10n.navTools,
        route: AppRoutes.tools,
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: themeColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              0,
              AppTokens.spaceLg,
              AppTokens.spaceLg,
            ),
            child: Column(
              key: const Key('quick_actions_sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.navQuickActions,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppTokens.spaceMd),
                for (final item in actions)
                  ListTile(
                    key: item.key,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: themeColors.accentOrnament,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item.icon,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    title: Text(item.title),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: themeColors.mutedText,
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.push(item.route);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _selectBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final isDark = theme.brightness == Brightness.dark;
    final selectedIndex = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppTokens.spaceMd,
          0,
          AppTokens.spaceMd,
          AppTokens.spaceSm,
        ),
        child: Container(
          height: 68,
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
                      ? themeColors.card.withValues(alpha: 0.88)
                      : Colors.white.withValues(alpha: 0.86),
                  borderRadius: AppTokens.pillBorderRadius,
                  border: Border.all(
                    color: isDark
                        ? themeColors.border
                        : Colors.white.withValues(alpha: 0.65),
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Row(
                    children: [
                      Expanded(
                        child: _NavBarItem(
                          itemKey: const Key('nav_tab_home'),
                          icon: Icons.home_outlined,
                          selectedIcon: Icons.home,
                          label: l10n.navHome,
                          selected: selectedIndex == 0,
                          onTap: () => _selectBranch(0),
                        ),
                      ),
                      Expanded(
                        child: _NavBarItem(
                          itemKey: const Key('nav_tab_quran'),
                          icon: Icons.menu_book_outlined,
                          selectedIcon: Icons.menu_book,
                          label: l10n.navQuran,
                          selected: selectedIndex == 1,
                          onTap: () => _selectBranch(1),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.spaceXs,
                        ),
                        child: Tooltip(
                          message: l10n.navQuickActions,
                          child: Material(
                            key: const Key('nav_quick_actions_button'),
                            color: AppColors.emerald,
                            shape: const CircleBorder(),
                            elevation: 3,
                            shadowColor:
                                AppColors.emerald.withValues(alpha: 0.45),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _openQuickActionsSheet(context),
                              child: const SizedBox(
                                width: 48,
                                height: 48,
                                child: Icon(
                                  Icons.add,
                                  color: Colors.black,
                                  size: 26,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _NavBarItem(
                          itemKey: const Key('nav_tab_learn'),
                          icon: Icons.school_outlined,
                          selectedIcon: Icons.school,
                          label: l10n.navLearn,
                          selected: selectedIndex == 2,
                          onTap: () => _selectBranch(2),
                        ),
                      ),
                      Expanded(
                        child: _NavBarItem(
                          itemKey: const Key('nav_tab_profile'),
                          icon: Icons.person_outline,
                          selectedIcon: Icons.person,
                          label: l10n.navProfile,
                          selected: selectedIndex == 3,
                          onTap: () => _selectBranch(3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.itemKey,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key itemKey;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final color =
        selected ? theme.colorScheme.primary : themeColors.mutedText;

    return InkWell(
      key: itemKey,
      borderRadius: AppTokens.pillBorderRadius,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTokens.minTouchTarget),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              color: color,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final completed = ref.read(onboardingRepositoryProvider).isCompleted();
  final hasLocation =
      ref.read(locationRepositoryProvider).loadSavedLocation() != null;
  final initialRoute =
      (completed || hasLocation) ? AppRoutes.home : AppRoutes.onboarding;
  final router = createAppRouter(initialLocation: initialRoute);
  ref.onDispose(router.dispose);
  return router;
});
