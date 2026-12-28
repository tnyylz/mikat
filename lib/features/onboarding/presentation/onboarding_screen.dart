import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/city_catalog.dart';
import 'package:mikat/core/services/location/city_entry.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/notification/notification_controller.dart';
import 'package:mikat/features/onboarding/presentation/onboarding_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Initial setup flow guiding users through location and notifications while
/// keeping every step optional and skippable.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _notificationsRequested = false;

  static const List<String> _presetCities = [
    'Istanbul',
    'London',
    'Makkah',
    'Cairo',
    'Ankara',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await ref.read(onboardingControllerProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  Future<void> _selectCity(CityEntry city) async {
    await ref.read(locationControllerProvider.notifier).selectManualCity(city);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
  }

  Future<void> _selectPresetCity(String cityName, CityCatalog catalog) async {
    final matches = catalog.searchCities(cityName, limit: 1);
    if (matches.isEmpty) return;
    await _selectCity(matches.first);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final locationState = ref.watch(locationControllerProvider);
    final activeLocation = locationState.activeLocation;
    final catalogAsync = ref.watch(cityCatalogProvider);
    final notifPermAsync = ref.watch(notificationPermissionsProvider);
    final notifGranted =
        (notifPermAsync.asData?.value.notificationsGranted ?? false) ||
            _notificationsRequested;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppTokens.spaceSm,
                  right: AppTokens.spaceMd,
                ),
                child: TextButton(
                  key: const Key('onboarding_skip_button'),
                  onPressed: _finishOnboarding,
                  child: Text(l10n.onboardingSkipAction),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.spaceLg,
                  AppTokens.spaceSm,
                  AppTokens.spaceLg,
                  AppTokens.spaceLg,
                ),
                children: [
                  Center(
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: themeColors.accentOrnament,
                        shape: BoxShape.circle,
                        border: Border.all(color: themeColors.border),
                      ),
                      child: Icon(
                        Icons.mosque_outlined,
                        size: 32,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  Text(
                    l10n.onboardingTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppTokens.spaceSm),
                  Text(
                    l10n.onboardingSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: themeColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceLg),
                  _PermissionSetupCard(
                    icon: Icons.location_on_outlined,
                    title: l10n.onboardingLocationTitle,
                    subtitle: activeLocation != null
                        ? '${activeLocation.cityName}, ${activeLocation.country}'
                        : l10n.onboardingLocationSubtitle,
                    actionLabel: activeLocation != null
                        ? l10n.onboardingEnabledChip
                        : l10n.onboardingAllowButton,
                    isCompleted: activeLocation != null,
                    isBusy: locationState.isBusy,
                    buttonKey: const Key('onboarding_location_button'),
                    onPressed: () async {
                      await ref
                          .read(locationControllerProvider.notifier)
                          .useApproximateGpsLocation();
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  _PermissionSetupCard(
                    icon: Icons.notifications_active_outlined,
                    title: l10n.onboardingNotificationsTitle,
                    subtitle: l10n.onboardingNotificationsSubtitle,
                    actionLabel: notifGranted
                        ? l10n.onboardingEnabledChip
                        : l10n.onboardingEnableButton,
                    isCompleted: notifGranted,
                    buttonKey: const Key('onboarding_notifications_button'),
                    onPressed: () async {
                      await ref
                          .read(notificationControllerProvider.notifier)
                          .requestPermissionsAndRefresh();
                      if (mounted) {
                        setState(() => _notificationsRequested = true);
                      }
                    },
                  ),
                  const SizedBox(height: AppTokens.spaceLg),
                  Row(
                    children: [
                      Expanded(child: Divider(color: themeColors.border)),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.spaceMd,
                        ),
                        child: Text(
                          l10n.onboardingManualCityDivider,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: themeColors.mutedText,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: themeColors.border)),
                    ],
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  TextField(
                    key: const Key('onboarding_city_search'),
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    decoration: InputDecoration(
                      hintText: l10n.onboardingCitySearchHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),
                  catalogAsync.when(
                    data: (catalog) {
                      if (_query.isEmpty) {
                        return Wrap(
                          spacing: AppTokens.spaceSm,
                          runSpacing: AppTokens.spaceSm,
                          children: [
                            for (final cityName in _presetCities)
                              ActionChip(
                                key: Key('onboarding_preset_$cityName'),
                                label: Text(cityName),
                                onPressed: () =>
                                    _selectPresetCity(cityName, catalog),
                              ),
                          ],
                        );
                      }

                      final matches = catalog.searchCities(_query, limit: 8);
                      if (matches.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTokens.spaceSm,
                          ),
                          child: Text(
                            l10n.locationNoResults,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: themeColors.mutedText,
                            ),
                          ),
                        );
                      }

                      return Card(
                        child: Column(
                          children: [
                            for (var i = 0; i < matches.length; i++) ...[
                              ListTile(
                                title: Text(matches[i].name),
                                subtitle: Text(matches[i].country),
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: themeColors.mutedText,
                                ),
                                onTap: () => _selectCity(matches[i]),
                              ),
                              if (i < matches.length - 1)
                                Divider(height: 1, color: themeColors.border),
                            ],
                          ],
                        ),
                      );
                    },
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppTokens.spaceSm),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.spaceLg,
                AppTokens.spaceSm,
                AppTokens.spaceLg,
                AppTokens.spaceLg,
              ),
              child: FilledButton.icon(
                key: const Key('onboarding_continue_button'),
                onPressed: _finishOnboarding,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.black,
                ),
                icon: const Icon(Icons.arrow_forward),
                label: Text(l10n.onboardingContinueAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionSetupCard extends StatelessWidget {
  const _PermissionSetupCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.isCompleted,
    required this.buttonKey,
    required this.onPressed,
    this.isBusy = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final bool isCompleted;
  final bool isBusy;
  final Key buttonKey;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Container(
      padding: const EdgeInsets.all(AppTokens.spaceMd),
      decoration: BoxDecoration(
        color: themeColors.card,
        borderRadius: AppTokens.cardBorderRadius,
        border: Border.all(
          color: isCompleted
              ? theme.colorScheme.primary.withValues(alpha: 0.45)
              : themeColors.border,
        ),
        boxShadow: AppTokens.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: themeColors.accentOrnament,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: AppTokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.spaceSm),
          FilledButton.tonal(
            key: buttonKey,
            onPressed: isBusy ? null : onPressed,
            style: FilledButton.styleFrom(
              minimumSize: const Size(84, 42),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: isBusy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
