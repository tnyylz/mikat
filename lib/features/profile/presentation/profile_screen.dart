import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/location/presentation/city_picker_screen.dart';
import 'package:mikat/features/dhikr/presentation/dhikr_controller.dart';
import 'package:mikat/features/onboarding/presentation/onboarding_controller.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_calculation_settings_screen.dart';
import 'package:mikat/features/profile/presentation/profile_controller.dart';
import 'package:mikat/features/quran/presentation/quran_controller.dart';
import 'package:mikat/features/settings/presentation/notification_settings_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Account-free local profile displaying device-only activity stats and grouped
/// access to application preferences.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _editNameDialog(
    BuildContext context,
    WidgetRef ref,
    String? currentName,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: currentName),
    );
    if (result != null) {
      await ref
          .read(profileControllerProvider.notifier)
          .setDisplayName(result);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final profile = ref.watch(profileControllerProvider);
    final quranPrefs = ref.watch(quranReaderPreferencesProvider);
    final dhikrState = ref.watch(dhikrControllerProvider);
    final location = ref.watch(locationControllerProvider).activeLocation;
    final lastRead = quranPrefs.lastRead;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          AppTokens.spaceSm,
          AppTokens.spaceLg,
          AppTokens.spaceLg,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            decoration: BoxDecoration(
              color: themeColors.card,
              borderRadius: AppTokens.cardBorderRadiusLg,
              border: Border.all(color: themeColors.border),
              boxShadow: AppTokens.softShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: themeColors.accentOrnament,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_outline,
                    size: 28,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppTokens.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.hasDisplayName
                            ? profile.displayName!
                            : l10n.profileGuestName,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.profileAccountFreeNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('profile_edit_name_button'),
                  onPressed: () =>
                      _editNameDialog(context, ref, profile.displayName),
                  icon: const Icon(Icons.edit_outlined),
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
              l10n.profileStatsTitle,
              style: theme.textTheme.labelLarge?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _ProfileStatCard(
                  icon: Icons.bookmark_outline,
                  label: l10n.profileStatBookmarks,
                  value: '${quranPrefs.bookmarks.length}',
                  onTap: () => context.go(AppRoutes.quran),
                ),
              ),
              const SizedBox(width: AppTokens.spaceSm),
              Expanded(
                child: _ProfileStatCard(
                  icon: Icons.menu_book_outlined,
                  label: l10n.profileStatLastRead,
                  value: lastRead != null
                      ? '${lastRead.surahNumber}:${lastRead.ayahNumber}'
                      : l10n.profileNoReadingYet,
                  onTap: () => context.go(
                    lastRead != null
                        ? AppRoutes.quranSurah(
                            lastRead.surahNumber,
                            ayahNumber: lastRead.ayahNumber,
                          )
                        : AppRoutes.quran,
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.spaceSm),
              Expanded(
                child: _ProfileStatCard(
                  icon: Icons.fingerprint,
                  label: l10n.profileStatDhikr,
                  value: '${dhikrState.count}',
                  onTap: () => context.push(AppRoutes.toolsDhikr),
                ),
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
              l10n.profileSettingsSection,
              style: theme.textTheme.labelLarge?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const Key('profile_open_settings_tile'),
                  leading: Icon(
                    Icons.tune_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.profileOpenAllSettings),
                  subtitle: Text(
                    '${l10n.settingsTheme} • ${l10n.settingsLanguage}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.profileSettings),
                ),
                Divider(height: 1, color: themeColors.border),
                ListTile(
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.settingsLocation),
                  subtitle: Text(
                    location?.cityName ?? l10n.settingsLocationNotSet,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CityPickerScreen(),
                    ),
                  ),
                ),
                Divider(height: 1, color: themeColors.border),
                ListTile(
                  leading: Icon(
                    Icons.notifications_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.settingsNotifications),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationSettingsScreen(),
                    ),
                  ),
                ),
                Divider(height: 1, color: themeColors.border),
                ListTile(
                  leading: Icon(
                    Icons.calculate_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.settingsCalculation),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PrayerCalculationSettingsScreen(),
                    ),
                  ),
                ),
                Divider(height: 1, color: themeColors.border),
                ListTile(
                  key: const Key('profile_replay_onboarding_tile'),
                  leading: Icon(
                    Icons.waving_hand_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.profileReplayOnboarding),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await ref
                        .read(onboardingControllerProvider.notifier)
                        .resetOnboarding();
                    if (context.mounted) {
                      context.go(AppRoutes.onboarding);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Material(
      color: themeColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppTokens.cardBorderRadius,
        side: BorderSide(color: themeColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spaceSm,
            vertical: AppTokens.spaceMd,
          ),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 22),
              const SizedBox(height: AppTokens.spaceXs),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: themeColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({this.initialName});

  final String? initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.profileEditNameTitle),
      content: TextField(
        key: const Key('profile_name_field'),
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(hintText: l10n.profileNameHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const Key('profile_save_name_button'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.profileSaveNameAction),
        ),
      ],
    );
  }
}
