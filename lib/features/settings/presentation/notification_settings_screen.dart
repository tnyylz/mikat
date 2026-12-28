import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/notification/notification_controller.dart';
import 'package:mikat/core/services/notification/notification_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Stitch-styled settings screen for per-prayer notifications, Android
/// permissions, Friday Surah Al-Kahf reminder, and Ramadan reminders.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final settings = ref.watch(notificationControllerProvider);
    final controller = ref.read(notificationControllerProvider.notifier);
    final permissionsAsync = ref.watch(notificationPermissionsProvider);
    final activePrayerCount =
        PrayerName.values.where((p) => settings.ruleFor(p).enabled).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsNotifications),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          AppTokens.spaceSm,
          AppTokens.spaceLg,
          112,
        ),
        children: [
          // Featured Friday Reminder card (Stitch hero card)
          Container(
            decoration: BoxDecoration(
              color: themeColors.card,
              gradient: theme.brightness == Brightness.dark
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        themeColors.champagneSurface,
                        AppColors.emerald.withValues(alpha: 0.12),
                      ],
                    ),
              borderRadius: AppTokens.cardBorderRadiusLg,
              border: Border.all(
                color: AppColors.emerald.withValues(alpha: 0.35),
              ),
              boxShadow: AppTokens.softShadow,
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  SwitchListTile(
                  key: const Key('friday_reminder_switch'),
                  secondary: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.menu_book_outlined,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(l10n.notifFridayToggle),
                  subtitle: Text(
                    l10n.notifFridayBody,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: themeColors.mutedText,
                    ),
                  ),
                  value: settings.fridayReminder.enabled,
                  onChanged: controller.setFridayReminderEnabled,
                ),
                if (settings.fridayReminder.enabled) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.spaceMd,
                      0,
                      AppTokens.spaceMd,
                      AppTokens.spaceMd,
                    ),
                    child: Wrap(
                      spacing: AppTokens.spaceSm,
                      runSpacing: AppTokens.spaceSm,
                      children: [
                        for (final mins
                            in FridayReminderSettings.supportedMinuteOptions)
                          ChoiceChip(
                            key: Key('friday_minutes_$mins'),
                            label: Text(
                              l10n.notifFridayMinutesBefore(mins.toString()),
                            ),
                            selected:
                                settings.fridayReminder.minutesBeforeDhuhr ==
                                    mins,
                            onSelected: (_) =>
                                controller.setFridayReminderMinutes(mins),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          ),

          const SizedBox(height: AppTokens.spaceMd),

          // Permissions card
          permissionsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (permissions) {
              final allGranted = permissions.notificationsGranted &&
                  permissions.exactAlarmsGranted;

              return Container(
                key: const Key('notif_permissions_card'),
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                decoration: BoxDecoration(
                  color: allGranted
                      ? themeColors.card
                      : themeColors.champagneSurface,
                  borderRadius: AppTokens.cardBorderRadius,
                  border: Border.all(
                    color: allGranted
                        ? AppColors.emerald.withValues(alpha: 0.4)
                        : themeColors.champagneBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          allGranted
                              ? Icons.verified_user_outlined
                              : Icons.notifications_paused_outlined,
                          color: allGranted
                              ? theme.colorScheme.primary
                              : themeColors.champagneText,
                        ),
                        const SizedBox(width: AppTokens.spaceSm),
                        Expanded(
                          child: Text(
                            l10n.notifPermissionsTitle,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.spaceXs),
                    if (!permissions.notificationsGranted)
                      Text(
                        l10n.notifPermissionNotificationsDenied,
                        key: const Key('notif_denied_notice'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      )
                    else if (!permissions.exactAlarmsGranted)
                      Text(
                        l10n.notifPermissionExactDenied,
                        key: const Key('exact_alarm_denied_notice'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      )
                    else
                      Text(
                        l10n.notifPermissionAllGranted,
                        key: const Key('notif_all_granted_notice'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                    if (!allGranted) ...[
                      const SizedBox(height: AppTokens.spaceMd),
                      FilledButton.icon(
                        key: const Key('notif_request_permissions_button'),
                        onPressed: controller.requestPermissionsAndRefresh,
                        icon: const Icon(Icons.notifications_active_outlined),
                        label: Text(l10n.notifRequestPermissionsButton),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: AppTokens.spaceLg),

          Row(
            children: [
              Text(
                l10n.notifPrayersSection.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: themeColors.mutedText,
                ),
              ),
              const Spacer(),
              Text(
                '$activePrayerCount / ${PrayerName.values.length}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: themeColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.spaceSm),

          for (var i = 0; i < PrayerName.values.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTokens.gutter),
            Card(
              clipBehavior: Clip.antiAlias,
              child: _PrayerNotificationTile(
                prayer: PrayerName.values[i],
                rule: settings.ruleFor(PrayerName.values[i]),
                onToggle: (enabled) => controller.setPrayerEnabled(
                  PrayerName.values[i],
                  enabled,
                ),
                onOffsetChanged: (offset) => controller.setPrayerOffset(
                  PrayerName.values[i],
                  offset,
                ),
              ),
            ),
          ],

          const SizedBox(height: AppTokens.spaceLg),
          Text(
            l10n.ramadanModeTitle.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: themeColors.mutedText,
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              key: const Key('ramadan_reminders_switch'),
              secondary: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.emerald.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.nights_stay_outlined,
                  color: theme.colorScheme.primary,
                ),
              ),
              title: Text(l10n.notifRamadanToggle),
              value: settings.ramadanRemindersEnabled,
              onChanged: controller.setRamadanRemindersEnabled,
            ),
          ),
          const SizedBox(height: AppTokens.gutter),
          Card(
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              key: const Key('lock_screen_verse_switch'),
              secondary: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: themeColors.champagneSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_outline,
                  color: themeColors.champagneText,
                ),
              ),
              title: Text(l10n.notifLockScreenVerseToggle),
              subtitle: Text(
                l10n.notifLockScreenVerseSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: themeColors.mutedText,
                ),
              ),
              value: settings.lockScreenVerseEnabled,
              onChanged: controller.setLockScreenVerseEnabled,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerNotificationTile extends StatelessWidget {
  const _PrayerNotificationTile({
    required this.prayer,
    required this.rule,
    required this.onToggle,
    required this.onOffsetChanged,
  });

  final PrayerName prayer;
  final PrayerNotificationRule rule;
  final ValueChanged<bool> onToggle;
  final ValueChanged<NotificationTimingOffset> onOffsetChanged;

  IconData _iconFor(PrayerName prayer) {
    switch (prayer) {
      case PrayerName.fajr:
        return Icons.wb_twilight;
      case PrayerName.sunrise:
        return Icons.wb_sunny_outlined;
      case PrayerName.dhuhr:
        return Icons.light_mode_outlined;
      case PrayerName.asr:
        return Icons.sunny;
      case PrayerName.maghrib:
        return Icons.nights_stay_outlined;
      case PrayerName.isha:
        return Icons.bedtime_outlined;
    }
  }

  String _offsetLabel(NotificationTimingOffset offset, AppLocalizations l10n) {
    switch (offset) {
      case NotificationTimingOffset.onTime:
        return l10n.notifOffsetOnTime;
      case NotificationTimingOffset.fifteenMinutesBefore:
        return l10n.notifOffset15Min;
      case NotificationTimingOffset.thirtyMinutesBefore:
        return l10n.notifOffset30Min;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: Key('notif_switch_${prayer.name}'),
          secondary: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rule.enabled
                  ? AppColors.emerald.withValues(alpha: 0.14)
                  : themeColors.iconWell,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _iconFor(prayer),
              size: 20,
              color: rule.enabled
                  ? theme.colorScheme.primary
                  : themeColors.mutedText,
            ),
          ),
          title: Text(localizedPrayerName(prayer, l10n)),
          value: rule.enabled,
          onChanged: onToggle,
        ),
        if (rule.enabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceMd,
              0,
              AppTokens.spaceMd,
              AppTokens.spaceMd,
            ),
            child: Wrap(
              spacing: AppTokens.spaceSm,
              runSpacing: AppTokens.spaceXs,
              children: [
                for (final offset in NotificationTimingOffset.values)
                  ChoiceChip(
                    key: Key('notif_offset_${prayer.name}_${offset.minutes}'),
                    label: Text(_offsetLabel(offset, l10n)),
                    selected: rule.offset == offset,
                    onSelected: (_) => onOffsetChanged(offset),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
