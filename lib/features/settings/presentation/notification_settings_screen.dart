import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/notification/notification_controller.dart';
import 'package:mikat/core/services/notification/notification_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Settings screen for per-prayer notifications, Android permissions, and
/// Friday reminder.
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsNotifications),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        children: [
          permissionsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (permissions) {
              final allGranted = permissions.notificationsGranted &&
                  permissions.exactAlarmsGranted;

              return Card(
                key: const Key('notif_permissions_card'),
                shape: RoundedRectangleBorder(
                  borderRadius: AppTokens.cardBorderRadius,
                  side: BorderSide(
                    color: allGranted
                        ? theme.colorScheme.primary.withValues(alpha: 0.35)
                        : themeColors.accentOrnament,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.notifPermissionsTitle,
                        style: theme.textTheme.titleMedium,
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
                ),
              );
            },
          ),
          const SizedBox(height: AppTokens.spaceLg),
          _SectionTitle(label: l10n.notifPrayersSection),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < PrayerName.values.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: AppTokens.spaceMd,
                      endIndent: AppTokens.spaceMd,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                    ),
                  _PrayerNotificationTile(
                    prayer: PrayerName.values[i],
                    rule: settings.ruleFor(PrayerName.values[i]),
                    onToggle: (enabled) =>
                        controller.setPrayerEnabled(PrayerName.values[i], enabled),
                    onOffsetChanged: (offset) =>
                        controller.setPrayerOffset(PrayerName.values[i], offset),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          _SectionTitle(label: l10n.notifFridaySection),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  child: SwitchListTile(
                    key: const Key('friday_reminder_switch'),
                    title: Text(l10n.notifFridayToggle),
                    value: settings.fridayReminder.enabled,
                    onChanged: controller.setFridayReminderEnabled,
                  ),
                ),
                if (settings.fridayReminder.enabled) ...[
                  Divider(
                    height: 1,
                    indent: AppTokens.spaceMd,
                    endIndent: AppTokens.spaceMd,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppTokens.spaceMd),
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
          const SizedBox(height: AppTokens.spaceLg),
          _SectionTitle(label: l10n.ramadanModeTitle),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppTokens.minTouchTarget,
              ),
              child: SwitchListTile(
                key: const Key('ramadan_reminders_switch'),
                title: Text(l10n.notifRamadanToggle),
                value: settings.ramadanRemindersEnabled,
                onChanged: controller.setRamadanRemindersEnabled,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Padding(
      padding: const EdgeInsets.only(
        left: AppTokens.spaceXs,
        bottom: AppTokens.spaceSm,
      ),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: themeColors.mutedText,
        ),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.minTouchTarget),
          child: SwitchListTile(
            key: Key('notif_switch_${prayer.name}'),
            title: Text(localizedPrayerName(prayer, l10n)),
            value: rule.enabled,
            onChanged: onToggle,
          ),
        ),
        if (rule.enabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceMd,
              0,
              AppTokens.spaceMd,
              AppTokens.spaceSm,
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
