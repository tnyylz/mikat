import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/location/presentation/city_picker_screen.dart';
import 'package:mikat/core/services/notification/notification_controller.dart';
import 'package:mikat/core/utils/date_formatters.dart';
import 'package:mikat/features/prayer_times/domain/kerahat_calculator.dart';
import 'package:mikat/features/prayer_times/domain/kerahat_config.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_calculation_settings_screen.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/features/settings/presentation/notification_settings_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Full daily prayer timetable with next active prayer progress, champagne-gold
/// kerahat intervals, and per-prayer notification toggles.
class DailyPrayerTimesScreen extends ConsumerStatefulWidget {
  const DailyPrayerTimesScreen({super.key});

  @override
  ConsumerState<DailyPrayerTimesScreen> createState() =>
      _DailyPrayerTimesScreenState();
}

class _DailyPrayerTimesScreenState
    extends ConsumerState<DailyPrayerTimesScreen> {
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

  double _computeProgress(HomePrayerSnapshot snapshot) {
    final nextIndex = PrayerName.values.indexOf(snapshot.nextPrayer.prayer);
    final prevPrayer = nextIndex > 0
        ? PrayerName.values[nextIndex - 1]
        : PrayerName.isha;
    var prevTime = snapshot.todayTimes.timeFor(prevPrayer);
    if (snapshot.nextPrayer.isTomorrow ||
        prevTime.isAfter(snapshot.nextPrayer.time)) {
      prevTime = prevTime.subtract(const Duration(days: 1));
    }
    final total = snapshot.nextPrayer.time.difference(prevTime).inSeconds;
    if (total <= 0) return 0.5;
    final elapsed = snapshot.nowInCity.difference(prevTime).inSeconds;
    return (elapsed / total).clamp(0.05, 1.0);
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

    if (location == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.prayerTimesTitle)),
        body: Center(
          child: FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CityPickerScreen(),
              ),
            ),
            icon: const Icon(Icons.location_on_outlined),
            label: Text(l10n.homeSelectLocationAction),
          ),
        ),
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

    final gregorianDate = AppDateFormatters.formatGregorianDate(
      snapshot.nowInCity,
      localeCode: localeCode,
    );
    final hijriDate = AppDateFormatters.formatHijriDate(
      snapshot.nowInCity,
      l10n: l10n,
    );
    final nextPrayerName = localizedPrayerName(snapshot.nextPrayer.prayer, l10n);
    final methodLabel = localizedMethodName(snapshot.effectiveMethod, l10n);
    final progress = _computeProgress(snapshot);
    final nextIndex = PrayerName.values.indexOf(snapshot.nextPrayer.prayer);
    final prevPrayer = nextIndex > 0
        ? PrayerName.values[nextIndex - 1]
        : PrayerName.isha;
    final prevPrayerTime = snapshot.todayTimes.timeFor(prevPrayer);

    final kerahatByType = <KerahatPeriodType, KerahatInterval>{
      for (final interval in snapshot.kerahatIntervals) interval.type: interval,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationSettingsScreen(),
              ),
            ),
            tooltip: l10n.settingsNotifications,
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          AppTokens.spaceSm,
          AppTokens.spaceLg,
          112,
        ),
        children: [
          // Location pill
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              borderRadius: AppTokens.pillBorderRadius,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CityPickerScreen(),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withValues(alpha: 0.12),
                  borderRadius: AppTokens.pillBorderRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppTokens.spaceXs),
                    Text(
                      location.country.isEmpty
                          ? location.cityName
                          : '${location.cityName}, ${location.country}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Text(
            l10n.prayerTimesTitle,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: AppTokens.spaceXs),
          Text(
            hijriDate.isEmpty ? gregorianDate : '$gregorianDate  •  $hijriDate',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: themeColors.mutedText,
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              borderRadius: AppTokens.pillBorderRadius,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PrayerCalculationSettingsScreen(),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: themeColors.card,
                  borderRadius: AppTokens.pillBorderRadius,
                  border: Border.all(color: themeColors.border),
                  boxShadow: AppTokens.softShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.tune,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppTokens.spaceSm),
                    Text(
                      methodLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),

          // Next Active Prayer Hero Card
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.16),
                        borderRadius: AppTokens.pillBorderRadius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.emerald,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.prayerNextActiveLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      l10n.prayerInDuration(
                        AppDateFormatters.formatCompactDuration(
                          snapshot.nextPrayer.remaining,
                          localeCode: localeCode,
                        ),
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: themeColors.mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        nextPrayerName,
                        style: theme.textTheme.headlineMedium,
                      ),
                    ),
                    Text(
                      AppDateFormatters.formatTime(
                        snapshot.nextPrayer.time,
                        localeCode: localeCode,
                      ),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w400,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceMd),
                ClipRRect(
                  borderRadius: AppTokens.pillBorderRadius,
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: themeColors.iconWell,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.emerald,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.spaceSm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${localizedPrayerName(prevPrayer, l10n)} ${AppDateFormatters.formatTime(prevPrayerTime, localeCode: localeCode)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: themeColors.mutedText,
                      ),
                    ),
                    Text(
                      '$nextPrayerName ${AppDateFormatters.formatTime(snapshot.nextPrayer.time, localeCode: localeCode)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: themeColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (snapshot.kerahatIntervals.isNotEmpty) ...[
            const SizedBox(height: AppTokens.spaceMd),
            Container(
              key: const Key('kerahat_section'),
              padding: const EdgeInsets.all(AppTokens.spaceMd),
              decoration: BoxDecoration(
                color: themeColors.champagneSurface,
                borderRadius: AppTokens.cardBorderRadius,
                border: Border.all(color: themeColors.champagneBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 20,
                        color: themeColors.champagneText,
                      ),
                      const SizedBox(width: AppTokens.spaceSm),
                      Text(
                        l10n.homeKerahatSectionTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.spaceXs),
                  Text(
                    l10n.kerahatLegendBody,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: themeColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppTokens.spaceLg),

          // Interleaved 6 prayers + 3 kerahat intervals
          for (final prayer in PrayerName.values) ...[
            _PrayerScheduleTile(
              prayer: prayer,
              name: localizedPrayerName(prayer, l10n),
              time: snapshot.todayTimes.timeFor(prayer),
              localeCode: localeCode,
              isNext: prayer == snapshot.nextPrayer.prayer &&
                  !snapshot.nextPrayer.isTomorrow,
              isPassed: snapshot.todayTimes
                  .timeFor(prayer)
                  .isBefore(snapshot.nowInCity),
              remaining: snapshot.nextPrayer.remaining,
              notificationEnabled: notifSettings.ruleFor(prayer).enabled,
              onToggleNotification: () {
                ref.read(notificationControllerProvider.notifier).setPrayerEnabled(
                      prayer,
                      !notifSettings.ruleFor(prayer).enabled,
                    );
              },
            ),
            const SizedBox(height: AppTokens.gutter),
            if (prayer == PrayerName.sunrise &&
                kerahatByType[KerahatPeriodType.afterSunrise] != null) ...[
              _KerahatRowCard(
                title: l10n.kerahatAfterSunriseTitle,
                description: l10n.kerahatAfterSunriseDesc(
                  KerahatConfig.current.afterSunriseMinutes ?? 0,
                ),
                interval: kerahatByType[KerahatPeriodType.afterSunrise]!,
                localeCode: localeCode,
              ),
              const SizedBox(height: AppTokens.gutter),
            ],
            if (prayer == PrayerName.sunrise &&
                kerahatByType[KerahatPeriodType.beforeDhuhr] != null) ...[
              _KerahatRowCard(
                title: l10n.kerahatBeforeDhuhrTitle,
                description: l10n.kerahatBeforeDhuhrDesc(
                  KerahatConfig.current.beforeDhuhrMinutes ?? 0,
                ),
                interval: kerahatByType[KerahatPeriodType.beforeDhuhr]!,
                localeCode: localeCode,
              ),
              const SizedBox(height: AppTokens.gutter),
            ],
            if (prayer == PrayerName.asr &&
                kerahatByType[KerahatPeriodType.beforeMaghrib] != null) ...[
              _KerahatRowCard(
                title: l10n.kerahatBeforeMaghribTitle,
                description: l10n.kerahatBeforeMaghribDesc(
                  KerahatConfig.current.beforeMaghribMinutes ?? 0,
                ),
                interval: kerahatByType[KerahatPeriodType.beforeMaghrib]!,
                localeCode: localeCode,
              ),
              const SizedBox(height: AppTokens.gutter),
            ],
          ],
        ],
      ),
    );
  }
}

class _PrayerScheduleTile extends StatelessWidget {
  const _PrayerScheduleTile({
    required this.prayer,
    required this.name,
    required this.time,
    required this.localeCode,
    required this.isNext,
    required this.isPassed,
    required this.remaining,
    required this.notificationEnabled,
    required this.onToggleNotification,
  });

  final PrayerName prayer;
  final String name;
  final DateTime time;
  final String localeCode;
  final bool isNext;
  final bool isPassed;
  final Duration remaining;
  final bool notificationEnabled;
  final VoidCallback onToggleNotification;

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final formattedTime = AppDateFormatters.formatTime(
      time,
      localeCode: localeCode,
    );

    return Opacity(
      opacity: isPassed && !isNext ? 0.72 : 1.0,
      child: Card(
        key: Key('prayer_row_${prayer.name}'),
        color: isNext
            ? AppColors.emerald.withValues(alpha: 0.14)
            : themeColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: AppTokens.cardBorderRadius,
          side: isNext
              ? const BorderSide(color: AppColors.emerald, width: 2.0)
              : BorderSide(color: themeColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceMd),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isNext ? AppColors.emerald : themeColors.iconWell,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconFor(prayer),
                  color: isNext
                      ? AppColors.lightText
                      : themeColors.mutedText,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          name,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(width: AppTokens.spaceSm),
                        if (isNext)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.emerald,
                              borderRadius: AppTokens.pillBorderRadius,
                            ),
                            child: Text(
                              l10n.prayerNextBadge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.lightText,
                              ),
                            ),
                          )
                        else if (isPassed)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: themeColors.iconWell,
                              borderRadius: AppTokens.pillBorderRadius,
                            ),
                            child: Text(
                              l10n.prayerPassedBadge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: themeColors.mutedText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (isNext) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.prayerInDuration(
                          AppDateFormatters.formatCompactDuration(
                            remaining,
                            localeCode: localeCode,
                          ),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                formattedTime,
                key: Key('prayer_time_${prayer.name}'),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isNext
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: AppTokens.spaceSm),
              IconButton(
                key: Key('prayer_notif_toggle_${prayer.name}'),
                onPressed: onToggleNotification,
                icon: Icon(
                  notificationEnabled
                      ? Icons.notifications_active
                      : Icons.notifications_off_outlined,
                  size: 20,
                  color: notificationEnabled
                      ? theme.colorScheme.primary
                      : themeColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KerahatRowCard extends StatelessWidget {
  const _KerahatRowCard({
    required this.title,
    required this.description,
    required this.interval,
    required this.localeCode,
  });

  final String title;
  final String description;
  final KerahatInterval interval;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final startStr = AppDateFormatters.formatTime(
      interval.start,
      localeCode: localeCode,
    );
    final endStr = AppDateFormatters.formatTime(
      interval.end,
      localeCode: localeCode,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spaceMd,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: themeColors.champagneSurface,
        borderRadius: AppTokens.cardBorderRadius,
        border: Border.all(color: themeColors.champagneBorder),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: themeColors.champagneText,
          ),
          const SizedBox(width: AppTokens.spaceSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.spaceSm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: themeColors.champagneBorder.withValues(alpha: 0.6),
              borderRadius: AppTokens.pillBorderRadius,
            ),
            child: Text(
              '$startStr – $endStr',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
