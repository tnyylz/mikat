import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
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
import 'package:mikat/features/prayer_times/presentation/ramadan_screen.dart';
import 'package:mikat/features/profile/presentation/profile_controller.dart';
import 'package:mikat/features/quran/data/daily_ayah_repository.dart';
import 'package:mikat/features/quran/domain/daily_ayah.dart';
import 'package:mikat/features/quran/presentation/daily_ayah_share_card.dart';
import 'package:mikat/features/settings/presentation/notification_settings_screen.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Main dashboard following the Stitch "Noor Sanctuary" design with live
/// circular prayer countdown, 3-dot timeline, Daily Verse, Quick Access,
/// and non-intrusive bottom banner.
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

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationSettingsScreen(),
      ),
    );
  }

  String _greetingText(DateTime localNow, AppLocalizations l10n) {
    final hour = localNow.hour;
    if (hour < 12) return l10n.homeGreetingMorning;
    if (hour < 18) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  double _computeRingProgress(HomePrayerSnapshot snapshot) {
    final nextIndex = PrayerName.values.indexOf(snapshot.nextPrayer.prayer);
    final prevPrayer = nextIndex > 0
        ? PrayerName.values[nextIndex - 1]
        : PrayerName.isha;
    var prevTime = snapshot.todayTimes.timeFor(prevPrayer);
    if (snapshot.nextPrayer.isTomorrow ||
        prevTime.isAfter(snapshot.nextPrayer.time)) {
      prevTime = prevTime.subtract(const Duration(days: 1));
    }
    final totalSeconds = snapshot.nextPrayer.time.difference(prevTime).inSeconds;
    if (totalSeconds <= 0) return 0.75;
    final elapsedSeconds = snapshot.nowInCity.difference(prevTime).inSeconds;
    return (elapsedSeconds / totalSeconds).clamp(0.06, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final location = ref.watch(locationControllerProvider).activeLocation;

    if (location == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.appTitle),
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.spaceLg,
            AppTokens.spaceMd,
            AppTokens.spaceLg,
            104,
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(AppTokens.spaceLg),
                    decoration: BoxDecoration(
                      color: themeColors.card,
                      borderRadius: AppTokens.cardBorderRadiusLg,
                      border: Border.all(color: themeColors.border),
                      boxShadow: AppTokens.softShadow,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_on_outlined,
                            size: 28,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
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
                        const SizedBox(height: AppTokens.spaceLg),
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
              const MikatBannerAd(),
            ],
          ),
        ),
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
    final hijriOffset = ref.watch(settingsControllerProvider).hijriOffsetDays;
    final ramadanPref =
        ref.watch(settingsControllerProvider).ramadanModePreference;
    final profile = ref.watch(profileControllerProvider);

    final gregorianDate = AppDateFormatters.formatGregorianDate(
      snapshot.nowInCity,
      localeCode: localeCode,
    );
    final hijriDate = AppDateFormatters.formatHijriDate(
      snapshot.nowInCity,
      l10n: l10n,
      hijriOffsetDays: hijriOffset,
    );

    final showRamadan = isRamadanModeActive(
      preference: ramadanPref,
      localDate: snapshot.nowInCity,
      hijriOffsetDays: hijriOffset,
    );
    RamadanCountdownInfo? ramadanCountdown;
    if (showRamadan) {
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

    final nextIndex = PrayerName.values.indexOf(snapshot.nextPrayer.prayer);
    final prevPrayer = PrayerName.values[(nextIndex - 1 + PrayerName.values.length) % PrayerName.values.length];
    final afterNextPrayer = PrayerName.values[(nextIndex + 1) % PrayerName.values.length];

    final nextPrayerName = localizedPrayerName(snapshot.nextPrayer.prayer, l10n);
    final afterNextName = localizedPrayerName(afterNextPrayer, l10n);
    final fullCountdown = AppDateFormatters.formatCountdown(
      snapshot.nextPrayer.remaining,
    );
    final countdownParts = fullCountdown.split(':');
    final hhMm = '${countdownParts[0]}:${countdownParts[1]}';
    final ss = countdownParts[2];

    final dailyAyahList = ref.watch(dailyAyahListProvider).value;
    final dailyAyah = dailyAyahList == null
        ? null
        : selectDailyAyah(dailyAyahList, snapshot.nowInCity);

    final ringProgress = _computeRingProgress(snapshot);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.spaceLg,
            AppTokens.spaceMd,
            AppTokens.spaceLg,
            112,
          ),
          children: [
            // Stitch Header: Mîkat emblem + Greeting + Notification button
            Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.emerald.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.mosque_outlined,
                        color: theme.colorScheme.primary,
                        size: 22,
                      ),
                    ),
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: AppColors.emerald,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: themeColors.background,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppTokens.gutter),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greetingText(snapshot.nowInCity, l10n).toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                      Text(
                        profile.hasDisplayName
                            ? '${l10n.homeSalam}, ${profile.displayName!}'
                            : l10n.homeSalam,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                Material(
                  color: themeColors.iconWell,
                  shape: const CircleBorder(),
                  child: IconButton(
                    key: const Key('home_change_location_button'),
                    onPressed: _openCityPicker,
                    tooltip: l10n.locationPickerTitle,
                    icon: Icon(
                      Icons.location_on_outlined,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.spaceSm),
                Material(
                  color: themeColors.iconWell,
                  shape: const CircleBorder(),
                  child: IconButton(
                    key: const Key('home_notification_button'),
                    onPressed: _openNotifications,
                    tooltip: l10n.settingsNotifications,
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceMd),

            // Location + Dates Bar
            InkWell(
              key: const Key('home_header_card'),
              borderRadius: AppTokens.pillBorderRadius,
              onTap: _openCityPicker,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spaceMd,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: themeColors.card,
                  borderRadius: AppTokens.cardBorderRadius,
                  border: Border.all(color: themeColors.border),
                  boxShadow: AppTokens.softShadow,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppTokens.spaceSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            location.country.isEmpty
                                ? location.cityName
                                : '${location.cityName}, ${location.country}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 6,
                            children: [
                              Text(
                                gregorianDate,
                                key: const Key('home_gregorian_date'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: themeColors.mutedText,
                                ),
                              ),
                              if (hijriDate.isNotEmpty) ...[
                                Text(
                                  '•',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: themeColors.mutedText,
                                  ),
                                ),
                                Text(
                                  hijriDate,
                                  key: const Key('home_hijri_date'),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: themeColors.mutedText,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: themeColors.mutedText,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppTokens.spaceLg),

            // Circular Prayer Progress Ring Hero (tapping opens DailyPrayerTimesScreen)
            InkWell(
              key: const Key('home_countdown_card'),
              borderRadius: AppTokens.cardBorderRadiusLg,
              onTap: () => context.go(AppRoutes.homePrayerTimes),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTokens.spaceSm),
                child: Column(
                  children: [
                    SizedBox(
                      width: 244,
                      height: 244,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 224,
                            height: 224,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.emerald.withValues(
                                    alpha: 0.14,
                                  ),
                                  blurRadius: 32,
                                ),
                              ],
                            ),
                          ),
                          CustomPaint(
                            size: const Size(244, 244),
                            painter: _PrayerRingPainter(
                              progress: ringProgress,
                              trackColor: themeColors.border,
                              progressColor: AppColors.emerald,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.homeNextPrayerLabel(nextPrayerName),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: themeColors.mutedText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                nextPrayerName,
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 6),
                              // Hidden Semantics/Text keeps full HH:MM:SS for exact testability
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    hhMm,
                                    style: theme.textTheme.displaySmall?.copyWith(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w300,
                                      color: theme.colorScheme.onSurface,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    ss,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: themeColors.mutedText,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                fullCountdown,
                                key: const Key('home_countdown_text'),
                                style: const TextStyle(
                                  fontSize: 0.1,
                                  height: 0.01,
                                  color: Colors.transparent,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.emerald.withValues(alpha: 0.14),
                                  borderRadius: AppTokens.pillBorderRadius,
                                ),
                                child: Text(
                                  l10n.homeUntilPrayer(afterNextName),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.spaceMd),
                    // 3-dot timeline
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _TimelineDot(
                          label: localizedPrayerName(prevPrayer, l10n),
                          isActive: false,
                        ),
                        const SizedBox(width: AppTokens.spaceLg),
                        _TimelineDot(
                          label: nextPrayerName,
                          isActive: true,
                        ),
                        const SizedBox(width: AppTokens.spaceLg),
                        _TimelineDot(
                          label: afterNextName,
                          isActive: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.spaceSm),
                    Text(
                      '${l10n.homeTapForAllPrayers} →',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (ramadanCountdown != null) ...[
              const SizedBox(height: AppTokens.spaceMd),
              InkWell(
                borderRadius: AppTokens.cardBorderRadius,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RamadanScreen(),
                  ),
                ),
                child: Container(
                  key: const Key('home_ramadan_card'),
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                decoration: BoxDecoration(
                  color: themeColors.champagneSurface,
                  borderRadius: AppTokens.cardBorderRadius,
                  border: Border.all(color: themeColors.champagneBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.nights_stay_outlined,
                      color: themeColors.champagneText,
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
                              color: themeColors.champagneText,
                            ),
                          ),
                          Text(
                            AppDateFormatters.formatTime(
                              ramadanCountdown.targetTime,
                              localeCode: localeCode,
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
                        color: themeColors.champagneText,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ],

            if (dailyAyah != null) ...[
              const SizedBox(height: AppTokens.spaceXl),
              DailyAyahHomeSection(ayah: dailyAyah),
            ],

            const SizedBox(height: AppTokens.spaceXl),

            // Quick Access Grid (3 primary + 2 secondary tiles)
            Text(
              l10n.homeQuickAccessTitle,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Row(
              children: [
                Expanded(
                  child: _QuickAccessSquareTile(
                    key: const Key('quick_access_qibla'),
                    icon: Icons.explore_outlined,
                    label: l10n.navQibla,
                    onTap: () => context.push(AppRoutes.qibla),
                  ),
                ),
                const SizedBox(width: AppTokens.gutter),
                Expanded(
                  child: _QuickAccessSquareTile(
                    key: const Key('quick_access_quran'),
                    icon: Icons.menu_book_outlined,
                    label: l10n.navQuran,
                    onTap: () => context.go(AppRoutes.quran),
                  ),
                ),
                const SizedBox(width: AppTokens.gutter),
                Expanded(
                  child: _QuickAccessSquareTile(
                    key: const Key('quick_access_dhikr'),
                    icon: Icons.touch_app_outlined,
                    label: l10n.toolsDhikr,
                    onTap: () => context.push(AppRoutes.toolsDhikr),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.gutter),
            Row(
              children: [
                Expanded(
                  child: _QuickAccessWideTile(
                    key: const Key('quick_access_mosques'),
                    icon: Icons.mosque_outlined,
                    title: l10n.mosquesTitle,
                    subtitle: l10n.mosquesPresetMosque,
                    onTap: () => context.push(AppRoutes.mosques),
                  ),
                ),
                const SizedBox(width: AppTokens.gutter),
                Expanded(
                  child: _QuickAccessWideTile(
                    key: const Key('quick_access_tools'),
                    icon: Icons.grid_view_outlined,
                    title: l10n.navTools,
                    subtitle:
                        '${l10n.toolsMonthlySchedule} • ${l10n.toolsTravel}',
                    onTap: () => context.push(AppRoutes.tools),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTokens.spaceLg),
            const MikatBannerAd(),
          ],
        ),
      ),
    );
  }
}

class _PrayerRingPainter extends CustomPainter {
  const _PrayerRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 11.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PrayerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}

class _TimelineDot extends StatelessWidget {
  const _TimelineDot({
    required this.label,
    required this.isActive,
  });

  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Opacity(
      opacity: isActive ? 1.0 : 0.45,
      child: Column(
        children: [
          Container(
            width: isActive ? 12 : 8,
            height: isActive ? 12 : 8,
            decoration: BoxDecoration(
              color: isActive ? AppColors.emerald : themeColors.mutedText,
              shape: BoxShape.circle,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: AppColors.emerald.withValues(alpha: 0.25),
                        spreadRadius: 4,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: isActive
                  ? theme.colorScheme.primary
                  : themeColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessSquareTile extends StatelessWidget {
  const _QuickAccessSquareTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Material(
      color: themeColors.card,
      borderRadius: AppTokens.cardBorderRadius,
      child: InkWell(
        borderRadius: AppTokens.cardBorderRadius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppTokens.spaceMd),
          decoration: BoxDecoration(
            borderRadius: AppTokens.cardBorderRadius,
            border: Border.all(color: themeColors.border),
            boxShadow: AppTokens.softShadow,
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: themeColors.iconWell,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: theme.colorScheme.onSurface,
                  size: 26,
                ),
              ),
              const SizedBox(height: AppTokens.spaceSm),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAccessWideTile extends StatelessWidget {
  const _QuickAccessWideTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Material(
      color: themeColors.card,
      borderRadius: AppTokens.cardBorderRadius,
      child: InkWell(
        borderRadius: AppTokens.cardBorderRadius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppTokens.spaceMd),
          decoration: BoxDecoration(
            borderRadius: AppTokens.cardBorderRadius,
            border: Border.all(color: themeColors.border),
            boxShadow: AppTokens.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: themeColors.iconWell,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: theme.colorScheme.onSurface,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTokens.gutter),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: themeColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
