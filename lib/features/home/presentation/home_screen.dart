import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/ads/mikat_banner_ad.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/location/presentation/city_picker_screen.dart';
import 'package:mikat/core/utils/date_formatters.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/domain/ramadan_mode.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/features/quran/data/daily_ayah_repository.dart';
import 'package:mikat/features/quran/domain/daily_ayah.dart';
import 'package:mikat/features/quran/presentation/daily_ayah_share_card.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Home screen displaying city, Gregorian/Hijri dates, live countdown, and the
/// six daily prayer times offline.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await ref.read(locationControllerProvider.notifier).refreshOnAppOpen();
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(locationControllerProvider.notifier).refreshOnAppOpen();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _openCityPicker() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CityPickerScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final location = ref.watch(locationControllerProvider).activeLocation;

    if (location == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.appTitle),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: AppTokens.cardBorderRadius,
                side: BorderSide(color: themeColors.accentOrnament),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceLg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 40,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: AppTokens.spaceSm),
                    Text(
                      l10n.homeNoLocationTitle,
                      textAlign: TextAlign.center,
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
                    FilledButton.icon(
                      key: const Key('home_select_location_button'),
                      onPressed: _openCityPicker,
                      icon: const Icon(Icons.search),
                      label: Text(l10n.homeSelectLocationAction),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: const MikatBannerAd(),
      );
    }

    final settings = ref.watch(prayerSettingsControllerProvider);
    final calculator = ref.watch(prayerTimeCalculatorProvider);
    final now = ref.watch(clockProvider)();
    final snapshot = buildHomePrayerSnapshot(
      calculator: calculator,
      location: location,
      settings: settings,
      instant: now,
    );

    final localeCode = Localizations.localeOf(context).languageCode;
    final gregorianDate = AppDateFormatters.formatGregorianDate(
      snapshot.nowInCity,
      localeCode: localeCode,
    );
    final appPrefs = ref.watch(settingsControllerProvider);
    final hijriOffsetDays = appPrefs.hijriOffsetDays;
    final hijriDate = AppDateFormatters.formatHijriDate(
      snapshot.nowInCity,
      l10n: l10n,
      hijriOffsetDays: hijriOffsetDays,
    );
    final ramadanActive = isRamadanModeActive(
      preference: appPrefs.ramadanModePreference,
      localDate: snapshot.nowInCity,
      hijriOffsetDays: hijriOffsetDays,
    );
    RamadanCountdownInfo? ramadanCountdown;
    if (ramadanActive) {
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
        settings: settings,
      );
      ramadanCountdown = resolveRamadanCountdown(
        now: snapshot.nowInCity,
        today: snapshot.todayTimes,
        tomorrow: tomorrowTimes,
      );
    }
    final nextPrayerName = localizedPrayerName(snapshot.nextPrayer.prayer, l10n);
    final dailyAyahList = ref.watch(dailyAyahListProvider).value;
    final dailyAyah = dailyAyahList == null
        ? null
        : selectDailyAyah(dailyAyahList, snapshot.nowInCity);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const Key('home_change_location_button'),
            onPressed: _openCityPicker,
            tooltip: l10n.locationPickerTitle,
            icon: const Icon(Icons.location_on_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        children: [
          Card(
            key: const Key('home_header_card'),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _openCityPicker,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppTokens.spaceXs),
                          Expanded(
                            child: Text(
                              location.country.isEmpty
                                  ? location.cityName
                                  : '${location.cityName}, ${location.country}',
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: themeColors.mutedText,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Text(
                        gregorianDate,
                        key: const Key('home_gregorian_date'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                      if (hijriDate.isNotEmpty) ...[
                        const SizedBox(height: AppTokens.spaceXs),
                        Text(
                          hijriDate,
                          key: const Key('home_hijri_date'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: themeColors.mutedText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          Card(
            key: const Key('home_countdown_card'),
            color: theme.colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.homeNextPrayerLabel(nextPrayerName),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (snapshot.nextPrayer.isTomorrow)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.spaceSm,
                            vertical: AppTokens.spaceXs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: AppTokens.cardBorderRadius,
                          ),
                          child: Text(
                            l10n.homeTomorrowTag,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.spaceSm),
                  Text(
                    AppDateFormatters.formatCountdown(
                      snapshot.nextPrayer.remaining,
                    ),
                    key: const Key('home_countdown_text'),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceXs),
                  Text(
                    AppDateFormatters.formatTime24(snapshot.nextPrayer.time),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          if (ramadanCountdown != null) ...[
            Card(
              key: const Key('home_ramadan_card'),
              shape: RoundedRectangleBorder(
                borderRadius: AppTokens.cardBorderRadius,
                side: BorderSide(color: themeColors.accentOrnament),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                child: Row(
                  children: [
                    Icon(
                      Icons.nights_stay_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppTokens.spaceSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ramadanCountdown.event == RamadanTargetEvent.iftar
                                ? l10n.ramadanIftarLabel
                                : l10n.ramadanSuhoorLabel,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          Text(
                            AppDateFormatters.formatTime24(
                              ramadanCountdown.targetTime,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: themeColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppDateFormatters.formatCountdown(
                        ramadanCountdown.remaining,
                      ),
                      key: const Key('home_ramadan_countdown'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
          ],
          for (var i = 0; i < PrayerName.values.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTokens.spaceSm),
            _PrayerRowCard(
              prayer: PrayerName.values[i],
              timeText: AppDateFormatters.formatTime24(
                snapshot.todayTimes.timeFor(PrayerName.values[i]),
              ),
              isNext: PrayerName.values[i] == snapshot.nextPrayer.prayer,
            ),
          ],
          if (snapshot.kerahatIntervals.isNotEmpty) ...[
            const SizedBox(height: AppTokens.spaceMd),
            Card(
              key: const Key('kerahat_section'),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                child: Text(
                  l10n.homeKerahatSectionTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          ],
          if (dailyAyah != null) ...[
            const SizedBox(height: AppTokens.spaceMd),
            DailyAyahHomeSection(ayah: dailyAyah),
          ],
        ],
      ),
      bottomNavigationBar: const MikatBannerAd(),
    );
  }
}

class _PrayerRowCard extends StatelessWidget {
  const _PrayerRowCard({
    required this.prayer,
    required this.timeText,
    required this.isNext,
  });

  final PrayerName prayer;
  final String timeText;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Card(
      key: Key('prayer_row_${prayer.name}'),
      shape: RoundedRectangleBorder(
        borderRadius: AppTokens.cardBorderRadius,
        side: isNext
            ? BorderSide(color: themeColors.accentOrnament, width: 2.0)
            : BorderSide.none,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTokens.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spaceMd,
            vertical: AppTokens.spaceSm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  localizedPrayerName(prayer, l10n),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: isNext ? FontWeight.w600 : FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                timeText,
                key: Key('prayer_time_${prayer.name}'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: isNext ? FontWeight.w600 : FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
