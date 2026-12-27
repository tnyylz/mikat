import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/location/presentation/city_picker_screen.dart';
import 'package:mikat/core/utils/date_formatters.dart';
import 'package:mikat/features/calendar/domain/monthly_schedule_generator.dart';
import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Monthly prayer timetable screen with previous/next month navigation.
class MonthlyScheduleScreen extends ConsumerStatefulWidget {
  const MonthlyScheduleScreen({super.key});

  @override
  ConsumerState<MonthlyScheduleScreen> createState() =>
      _MonthlyScheduleScreenState();
}

class _MonthlyScheduleScreenState extends ConsumerState<MonthlyScheduleScreen> {
  late int _year;
  late int _month;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final now = ref.read(clockProvider)();
    final location = ref.read(locationControllerProvider).activeLocation;
    if (location != null) {
      final tzLoc = TimezoneInitializer.resolveLocation(location.timeZoneId);
      final cityNow = tz.TZDateTime.from(now.toUtc(), tzLoc);
      _year = cityNow.year;
      _month = cityNow.month;
    } else {
      _year = now.year;
      _month = now.month;
    }
    _initialized = true;
  }

  void _shiftMonth(int delta) {
    final shifted = DateTime.utc(_year, _month + delta, 1);
    setState(() {
      _year = shifted.year;
      _month = shifted.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final location = ref.watch(locationControllerProvider).activeLocation;

    if (location == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.toolsMonthlySchedule)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceLg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.homeNoLocationTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppTokens.spaceSm),
                    Text(
                      l10n.homeNoLocationSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: themeColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: AppTokens.spaceMd),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CityPickerScreen(),
                          ),
                        );
                      },
                      child: Text(l10n.homeSelectLocationAction),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final settings = ref.watch(prayerSettingsControllerProvider);
    final calculator = ref.watch(prayerTimeCalculatorProvider);
    final hijriOffsetDays = ref.watch(settingsControllerProvider).hijriOffsetDays;
    final localeCode = Localizations.localeOf(context).languageCode;
    final now = ref.watch(clockProvider)();
    final tzLoc = TimezoneInitializer.resolveLocation(location.timeZoneId);
    final todayInCity = tz.TZDateTime.from(now.toUtc(), tzLoc);

    final days = generateMonthlyPrayerSchedule(
      calculator: calculator,
      location: location,
      settings: settings,
      year: _year,
      month: _month,
    );

    final monthLabel = DateFormat.yMMMM(localeCode).format(
      DateTime(_year, _month, 1),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.toolsMonthlySchedule),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceMd,
              AppTokens.spaceSm,
              AppTokens.spaceMd,
              AppTokens.spaceSm,
            ),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spaceSm,
                  vertical: AppTokens.spaceXs,
                ),
                child: Row(
                  children: [
                    IconButton(
                      key: const Key('schedule_prev_month'),
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            monthLabel,
                            key: const Key('schedule_month_label'),
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            location.cityName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: themeColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('schedule_next_month'),
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.spaceMd,
                0,
                AppTokens.spaceMd,
                AppTokens.spaceMd,
              ),
              itemCount: days.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppTokens.spaceSm),
              itemBuilder: (context, index) {
                final dayTimes = days[index];
                final isToday = dayTimes.year == todayInCity.year &&
                    dayTimes.month == todayInCity.month &&
                    dayTimes.day == todayInCity.day;
                final hijri = AppDateFormatters.formatHijriDate(
                  DateTime(dayTimes.year, dayTimes.month, dayTimes.day),
                  l10n: l10n,
                  hijriOffsetDays: hijriOffsetDays,
                );

                return Card(
                  key: Key('schedule_day_${dayTimes.day}'),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppTokens.cardBorderRadius,
                    side: isToday
                        ? BorderSide(
                            color: themeColors.accentOrnament,
                            width: 2.0,
                          )
                        : BorderSide.none,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.spaceMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${dayTimes.day} $monthLabel',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight:
                                    isToday ? FontWeight.w700 : FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              hijri,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: themeColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTokens.spaceSm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final prayer in PrayerName.values)
                              Column(
                                children: [
                                  Text(
                                    localizedPrayerName(prayer, l10n),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: themeColors.mutedText,
                                    ),
                                  ),
                                  const SizedBox(height: AppTokens.spaceXs),
                                  Text(
                                    AppDateFormatters.formatTime24(
                                      dayTimes.timeFor(prayer),
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
