import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/location/presentation/city_picker_screen.dart';
import 'package:mikat/features/qibla/data/compass_service.dart';
import 'package:mikat/features/qibla/data/magnetic_declination_service.dart';
import 'package:mikat/features/qibla/domain/qibla_calculator.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Stitch-styled Qibla compass screen with true-north magnetic declination
/// correction, distance to Kaaba, calibration banner, and sensorless fallback.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  void _openCityPicker(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CityPickerScreen(),
      ),
    );
  }

  String _cardinalDirection(double bearing, String localeCode) {
    final normalized = QiblaCalculator.normalizeDegrees(bearing);
    const en = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    const tr = ['K', 'KD', 'D', 'GD', 'G', 'GB', 'B', 'KB'];
    final index = ((normalized + 22.5) ~/ 45) % 8;
    return localeCode == 'tr' ? tr[index] : en[index];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final location = ref.watch(locationControllerProvider).activeLocation;

    if (location == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navQibla)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              AppTokens.spaceMd,
              AppTokens.spaceLg,
              112,
            ),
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
                      Icons.explore_outlined,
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
                    l10n.qiblaNoLocationSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: themeColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceLg),
                  FilledButton.icon(
                    key: const Key('qibla_select_location_button'),
                    onPressed: () => _openCityPicker(context),
                    icon: const Icon(Icons.search),
                    label: Text(l10n.homeSelectLocationAction),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final qiblaBearing = QiblaCalculator.calculateQiblaBearing(
      latitude: location.latitude,
      longitude: location.longitude,
    );
    final distanceKm = QiblaCalculator.distanceToKaabaKm(
      latitude: location.latitude,
      longitude: location.longitude,
    ).round();
    final declination = ref
        .read(magneticDeclinationServiceProvider)
        .getDeclinationDegrees(
          latitude: location.latitude,
          longitude: location.longitude,
        );
    final compassStream = ref.watch(compassServiceProvider).readings;
    final cardinal = _cardinalDirection(qiblaBearing, localeCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navQibla),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTokens.spaceSm),
            child: Material(
              color: themeColors.iconWell,
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: () => _openCityPicker(context),
                tooltip: l10n.locationPickerTitle,
                icon: const Icon(Icons.location_on_outlined),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<CompassReading>(
        stream: compassStream,
        builder: (context, snapshot) {
          final hasSensorError = snapshot.hasError;
          final reading = snapshot.data;
          final trueHeading = reading == null
              ? null
              : QiblaCalculator.applyMagneticDeclination(
                  magneticHeadingDegrees: reading.headingDegrees,
                  declinationDegrees: declination,
                );
          final isAligned = trueHeading != null &&
              QiblaCalculator.isAlignedWithQibla(
                trueHeadingDegrees: trueHeading,
                qiblaBearingDegrees: qiblaBearing,
              );
          final needsCalibration = reading != null &&
              (reading.shouldCalibrate ||
                  (reading.accuracyDegrees >= 0 &&
                      reading.accuracyDegrees > 25));

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              AppTokens.spaceSm,
              AppTokens.spaceLg,
              112,
            ),
            children: [
              // Location selector pill
              Center(
                child: InkWell(
                  borderRadius: AppTokens.pillBorderRadius,
                  onTap: () => _openCityPicker(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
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
                          Icons.location_on_outlined,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          location.country.isEmpty
                              ? location.cityName
                              : '${location.cityName}, ${location.country}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: themeColors.mutedText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spaceLg),

              if (hasSensorError)
                Card(
                  key: const Key('qibla_no_sensor_card'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.spaceLg),
                    child: Column(
                      children: [
                        Icon(
                          Icons.explore_off_outlined,
                          size: 40,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: AppTokens.spaceSm),
                        Text(
                          l10n.qiblaNoSensorTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppTokens.spaceXs),
                        Text(
                          l10n.qiblaNoSensorSubtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: themeColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Center(
                  child: _QiblaCompassDial(
                    key: const Key('qibla_compass_dial'),
                    northLabel: l10n.qiblaNorthShort,
                    trueHeadingDegrees: trueHeading ?? 0,
                    qiblaBearingDegrees: qiblaBearing,
                    hasReading: reading != null,
                    isAligned: isAligned,
                    bearingLabel: l10n.qiblaBearingLabel.toUpperCase(),
                    bearingText:
                        '${qiblaBearing.toStringAsFixed(1)}° $cardinal',
                    distanceText: '$distanceKm km',
                  ),
                ),

              const SizedBox(height: AppTokens.spaceMd),

              if (isAligned)
                Center(
                  child: Container(
                    key: const Key('qibla_aligned_badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.2),
                      borderRadius: AppTokens.pillBorderRadius,
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.emerald,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.qiblaAlignedLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: AppTokens.spaceMd),

              Card(
                key: const Key('qibla_bearing_card'),
                shape: RoundedRectangleBorder(
                  borderRadius: AppTokens.cardBorderRadius,
                  side: isAligned
                      ? const BorderSide(color: AppColors.emerald, width: 2.0)
                      : BorderSide(color: themeColors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.qiblaBearingLabel,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: themeColors.mutedText,
                              ),
                            ),
                            Text(
                              '${qiblaBearing.toStringAsFixed(1)}°',
                              key: const Key('qibla_bearing_value'),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${l10n.qiblaDeclinationLabel}: ${declination >= 0 ? '+' : ''}${declination.toStringAsFixed(1)}°',
                        key: const Key('qibla_declination_value'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: themeColors.mutedText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (needsCalibration) ...[
                const SizedBox(height: AppTokens.spaceMd),
                Container(
                  key: const Key('qibla_calibration_warning'),
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  decoration: BoxDecoration(
                    color: themeColors.champagneSurface,
                    borderRadius: AppTokens.cardBorderRadius,
                    border: Border.all(color: themeColors.champagneBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: themeColors.champagneBorder
                              .withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.screen_rotation_outlined,
                          color: themeColors.champagneText,
                        ),
                      ),
                      const SizedBox(width: AppTokens.gutter),
                      Expanded(
                        child: Text(
                          l10n.qiblaCalibrationWarning,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _QiblaCompassDial extends StatelessWidget {
  const _QiblaCompassDial({
    super.key,
    required this.northLabel,
    required this.trueHeadingDegrees,
    required this.qiblaBearingDegrees,
    required this.hasReading,
    required this.isAligned,
    required this.bearingLabel,
    required this.bearingText,
    required this.distanceText,
  });

  final String northLabel;
  final double trueHeadingDegrees;
  final double qiblaBearingDegrees;
  final bool hasReading;
  final bool isAligned;
  final String bearingLabel;
  final String bearingText;
  final String distanceText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    final dialRotationRadians =
        hasReading ? -trueHeadingDegrees * (math.pi / 180.0) : 0.0;
    final qiblaRelativeDegrees = hasReading
        ? qiblaBearingDegrees - trueHeadingDegrees
        : qiblaBearingDegrees;
    final qiblaRotationRadians = qiblaRelativeDegrees * (math.pi / 180.0);

    return SizedBox(
      width: 276,
      height: 276,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isAligned)
            Container(
              width: 264,
              height: 264,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emerald.withValues(alpha: 0.22),
                    blurRadius: 32,
                  ),
                ],
              ),
            ),
          Transform.rotate(
            angle: dialRotationRadians,
            child: Container(
              width: 256,
              height: 256,
              decoration: BoxDecoration(
                color: themeColors.card,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isAligned
                      ? AppColors.emerald.withValues(alpha: 0.5)
                      : themeColors.border,
                  width: 2.0,
                ),
                boxShadow: AppTokens.softShadow,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppTokens.spaceSm),
                  child: Text(
                    northLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: themeColors.mutedText,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Orbiting Kaaba indicator along rim
          Transform.rotate(
            angle: qiblaRotationRadians,
            child: Align(
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isAligned
                          ? AppColors.emerald
                          : themeColors.iconWell,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isAligned
                            ? AppColors.emerald
                            : themeColors.border,
                      ),
                      boxShadow: isAligned ? AppTokens.glowShadow : null,
                    ),
                    child: Icon(
                      Icons.mosque_outlined,
                      size: 18,
                      color: isAligned
                          ? AppColors.lightText
                          : theme.colorScheme.primary,
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 12,
                    color: AppColors.emerald,
                  ),
                ],
              ),
            ),
          ),
          // Center inner ring card
          Container(
            width: 156,
            height: 156,
            decoration: BoxDecoration(
              color: isAligned
                  ? AppColors.emerald.withValues(alpha: 0.08)
                  : themeColors.background,
              shape: BoxShape.circle,
              border: Border.all(
                color: isAligned
                    ? AppColors.emerald.withValues(alpha: 0.45)
                    : themeColors.border,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  bearingLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bearingText,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w400,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  distanceText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
