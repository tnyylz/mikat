import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/ads/ad_consent_service.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/location/presentation/city_picker_screen.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_calculation_settings_screen.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';
import 'package:mikat/features/settings/presentation/notification_settings_screen.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Grouped settings screen (Appearance, Location, and Prayer Calculation).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final preferences = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final location = ref.watch(locationControllerProvider).activeLocation;
    final calcSettings = ref.watch(prayerSettingsControllerProvider);
    final effectiveMethod =
        calcSettings.effectiveMethod(countryCode: location?.countryCode);

    final locationSubtitle = location == null
        ? l10n.settingsLocationNotSet
        : '${location.cityName} (${location.source == LocationSource.gps ? l10n.settingsLocationSourceGps : l10n.settingsLocationSourceManual})';
    final asrLabel = calcSettings.asrJurisprudence == AsrJurisprudence.hanafi
        ? l10n.calcAsrHanafi
        : l10n.calcAsrStandard;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navSettings),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          AppTokens.spaceSm,
          AppTokens.spaceLg,
          112,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppTokens.spaceXs,
              bottom: AppTokens.spaceSm,
            ),
            child: Text(
              l10n.settingsAppearanceSection,
              style: theme.textTheme.labelLarge?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ),
          _PreferenceGroupCard(
            title: l10n.settingsTheme,
            children: [
              _OptionTile(
                key: const Key('theme_option_system'),
                label: l10n.settingsThemeSystem,
                selected:
                    preferences.themePreference == AppThemePreference.system,
                onTap: () =>
                    controller.setThemePreference(AppThemePreference.system),
              ),
              _OptionTile(
                key: const Key('theme_option_light'),
                label: l10n.settingsThemeLight,
                selected:
                    preferences.themePreference == AppThemePreference.light,
                onTap: () =>
                    controller.setThemePreference(AppThemePreference.light),
              ),
              _OptionTile(
                key: const Key('theme_option_dark'),
                label: l10n.settingsThemeDark,
                selected:
                    preferences.themePreference == AppThemePreference.dark,
                onTap: () =>
                    controller.setThemePreference(AppThemePreference.dark),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.spaceMd),
          _PreferenceGroupCard(
            title: l10n.settingsLanguage,
            children: [
              _OptionTile(
                key: const Key('language_option_system'),
                label: l10n.settingsLanguageSystem,
                selected: preferences.languagePreference ==
                    AppLanguagePreference.system,
                onTap: () => controller
                    .setLanguagePreference(AppLanguagePreference.system),
              ),
              _OptionTile(
                key: const Key('language_option_tr'),
                label: l10n.settingsLanguageTurkish,
                selected:
                    preferences.languagePreference == AppLanguagePreference.tr,
                onTap: () =>
                    controller.setLanguagePreference(AppLanguagePreference.tr),
              ),
              _OptionTile(
                key: const Key('language_option_en'),
                label: l10n.settingsLanguageEnglish,
                selected:
                    preferences.languagePreference == AppLanguagePreference.en,
                onTap: () =>
                    controller.setLanguagePreference(AppLanguagePreference.en),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.spaceLg),
          Padding(
            padding: const EdgeInsets.only(
              left: AppTokens.spaceXs,
              bottom: AppTokens.spaceSm,
            ),
            child: Text(
              l10n.settingsPrayerSection,
              style: theme.textTheme.labelLarge?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  child: ListTile(
                    key: const Key('settings_location_tile'),
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.settingsLocation),
                    subtitle: Text(
                      locationSubtitle,
                      style: TextStyle(color: themeColors.mutedText),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CityPickerScreen(),
                        ),
                      );
                    },
                  ),
                ),
                Divider(
                  height: 1,
                  indent: AppTokens.spaceMd,
                  endIndent: AppTokens.spaceMd,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  child: ListTile(
                    key: const Key('settings_calculation_tile'),
                    leading: Icon(
                      Icons.tune_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.settingsCalculation),
                    subtitle: Text(
                      '${localizedMethodName(effectiveMethod, l10n)} · $asrLabel',
                      style: TextStyle(color: themeColors.mutedText),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const PrayerCalculationSettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                Divider(
                  height: 1,
                  indent: AppTokens.spaceMd,
                  endIndent: AppTokens.spaceMd,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  child: ListTile(
                    key: const Key('settings_notifications_tile'),
                    leading: Icon(
                      Icons.notifications_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.settingsNotifications),
                    subtitle: Text(
                      l10n.settingsNotificationsSubtitle,
                      style: TextStyle(color: themeColors.mutedText),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NotificationSettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                Divider(
                  height: 1,
                  indent: AppTokens.spaceMd,
                  endIndent: AppTokens.spaceMd,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.settingsHijriAdjustment,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Wrap(
                        spacing: AppTokens.spaceSm,
                        children: [
                          for (var offset = AppPreferences.minHijriOffsetDays;
                              offset <= AppPreferences.maxHijriOffsetDays;
                              offset++)
                            ChoiceChip(
                              key: Key('hijri_offset_$offset'),
                              label: Text(offset > 0 ? '+$offset' : '$offset'),
                              selected: preferences.hijriOffsetDays == offset,
                              onSelected: (_) =>
                                  controller.setHijriOffsetDays(offset),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  indent: AppTokens.spaceMd,
                  endIndent: AppTokens.spaceMd,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.ramadanModeTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Wrap(
                        spacing: AppTokens.spaceSm,
                        children: [
                          ChoiceChip(
                            key: const Key('ramadan_mode_auto'),
                            label: Text(l10n.ramadanModeAuto),
                            selected: preferences.ramadanModePreference ==
                                RamadanModePreference.auto,
                            onSelected: (_) => controller
                                .setRamadanModePreference(
                                    RamadanModePreference.auto),
                          ),
                          ChoiceChip(
                            key: const Key('ramadan_mode_on'),
                            label: Text(l10n.ramadanModeOn),
                            selected: preferences.ramadanModePreference ==
                                RamadanModePreference.on,
                            onSelected: (_) => controller
                                .setRamadanModePreference(
                                    RamadanModePreference.on),
                          ),
                          ChoiceChip(
                            key: const Key('ramadan_mode_off'),
                            label: Text(l10n.ramadanModeOff),
                            selected: preferences.ramadanModePreference ==
                                RamadanModePreference.off,
                            onSelected: (_) => controller
                                .setRamadanModePreference(
                                    RamadanModePreference.off),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          Padding(
            padding: const EdgeInsets.only(
              left: AppTokens.spaceXs,
              bottom: AppTokens.spaceSm,
            ),
            child: Text(
              l10n.settingsPrivacySection,
              style: theme.textTheme.labelLarge?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  child: ListTile(
                    key: const Key('settings_privacy_policy_tile'),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.privacy_tip_outlined,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    title: Text(l10n.privacyPolicyTitle),
                    subtitle: Text(l10n.privacyPolicySubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(AppRoutes.settingsPrivacy),
                  ),
                ),
                Divider(
                  height: 1,
                  indent: AppTokens.spaceMd,
                  endIndent: AppTokens.spaceMd,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  child: ListTile(
                    key: const Key('settings_ad_consent_tile'),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.ads_click_outlined,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    title: Text(l10n.adConsentTitle),
                    subtitle: Text(l10n.adConsentSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final status = await ref
                          .read(adConsentControllerProvider.notifier)
                          .openPrivacyOptions();
                      if (!context.mounted) return;
                      final message = status.lastError == null
                          ? l10n.adConsentUpdated
                          : l10n.adConsentUnavailable;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(message)),
                      );
                    },
                  ),
                ),
                Divider(
                  height: 1,
                  indent: AppTokens.spaceMd,
                  endIndent: AppTokens.spaceMd,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  child: ListTile(
                    key: const Key('settings_sources_licenses_tile'),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.info_outline,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    title: Text(l10n.sourcesLicensesTitle),
                    subtitle: Text(l10n.sourcesLicensesSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(AppRoutes.settingsSources),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          Center(
            child: Text(
              '${l10n.appTitle} • v1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceGroupCard extends StatelessWidget {
  const _PreferenceGroupCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceMd,
              AppTokens.spaceMd,
              AppTokens.spaceMd,
              AppTokens.spaceSm,
            ),
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Divider(
            height: 1,
            color: themeColors.accentOrnament.withValues(alpha: 0.3),
          ),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: AppTokens.spaceMd,
                endIndent: AppTokens.spaceMd,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppTokens.minTouchTarget),
      child: ListTile(
        title: Text(label),
        trailing: selected
            ? Icon(Icons.check, color: colorScheme.primary)
            : null,
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}
