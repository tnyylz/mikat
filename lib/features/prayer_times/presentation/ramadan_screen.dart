import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/notification/notification_controller.dart';
import 'package:mikat/core/utils/date_formatters.dart';
import 'package:mikat/features/prayer_times/domain/ramadan_mode.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Stitch-styled dedicated Ramadan Mode screen displaying Iftar/Suhoor countdowns
/// and Ramadan reminder controls.
class RamadanScreen extends ConsumerStatefulWidget {
  const RamadanScreen({super.key});

  @override
  ConsumerState<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends ConsumerState<RamadanScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final location = ref.watch(locationControllerProvider).activeLocation;
    final calcSettings = ref.watch(prayerSettingsControllerProvider);
    final notifSettings = ref.watch(notificationControllerProvider);
    final hijriOffset = ref.watch(settingsControllerProvider).hijriOffsetDays;

    if (location == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.ramadanModeTitle)),
        body: Center(child: Text(l10n.homeNoLocationTitle)),
      );
    }

    final calculator = ref.watch(prayerTimeCalculatorProvider);
    final now = ref.watch(clockProvider)();
    final snapshot = buildHomePrayerSnapshot(
      calculator: calculator,
      location: location,
      settings: calcSettings,
      instant: now,
    );

    final tomorrowDate = DateTime.utc(
      snapshot.nowInCity.year,
      snapshot.nowInCity.month,
      snapshot.nowInCity.day + 1,
    );
    final tomorrowTimes = calculator.calculateForDate(
      latitude: location.latitude,
      longitude: location.longitude,
      timeZoneId: location.timeZoneId,
      countryCode: location.countryCode,
      year: tomorrowDate.year,
      month: tomorrowDate.month,
      day: tomorrowDate.day,
      settings: calcSettings,
    );
    final countdown = resolveRamadanCountdown(
      now: snapshot.nowInCity,
      today: snapshot.todayTimes,
      tomorrow: tomorrowTimes,
    );
    final hijriDate = AppDateFormatters.formatHijriDate(
      snapshot.nowInCity,
      l10n: l10n,
      hijriOffsetDays: hijriOffset,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ramadanModeTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          AppTokens.spaceSm,
          AppTokens.spaceLg,
          112,
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: themeColors.champagneSurface,
                borderRadius: AppTokens.pillBorderRadius,
                border: Border.all(color: themeColors.champagneBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.nights_stay_outlined,
                    size: 16,
                    color: themeColors.champagneText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.ramadanModeTitle.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: themeColors.champagneText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (hijriDate.isNotEmpty) ...[
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              hijriDate,
              style: theme.textTheme.headlineMedium,
            ),
          ],
          const SizedBox(height: AppTokens.spaceLg),

          // Primary Iftar / Suhoor Countdown Card
          Container(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            decoration: BoxDecoration(
              color: themeColors.card,
              borderRadius: AppTokens.cardBorderRadiusLg,
              border: Border.all(
                color: AppColors.emerald.withValues(alpha: 0.35),
              ),
              boxShadow: AppTokens.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.wb_twilight,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppTokens.gutter),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            countdown.event == RamadanTargetEvent.iftar
                                ? l10n.ramadanIftarLabel
                                : l10n.ramadanSuhoorLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          Text(
                            AppDateFormatters.formatTime(
                              countdown.targetTime,
                              localeCode: localeCode,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: themeColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Text(
                  AppDateFormatters.formatCountdown(countdown.remaining),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w400,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),

          // Champagne End of Suhoor (Fajr) summary card
          Container(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            decoration: BoxDecoration(
              color: themeColors.champagneSurface,
              borderRadius: AppTokens.cardBorderRadiusLg,
              border: Border.all(color: themeColors.champagneBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: themeColors.champagneBorder.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.nights_stay_outlined,
                    color: themeColors.champagneText,
                  ),
                ),
                const SizedBox(width: AppTokens.gutter),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.prayerFajr,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: themeColors.champagneText,
                        ),
                      ),
                      Text(
                        AppDateFormatters.formatTime(
                          snapshot.todayTimes.fajr,
                          localeCode: localeCode,
                        ),
                        style: theme.textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.prayerMaghrib,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: themeColors.champagneText,
                      ),
                    ),
                    Text(
                      AppDateFormatters.formatTime(
                        snapshot.todayTimes.maghrib,
                        localeCode: localeCode,
                      ),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),

          Card(
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              title: Text(l10n.notifRamadanToggle),
              value: notifSettings.ramadanRemindersEnabled,
              onChanged: (value) {
                ref
                    .read(notificationControllerProvider.notifier)
                    .setRamadanRemindersEnabled(value);
              },
            ),
          ),
        ],
      ),
    );
  }
}
