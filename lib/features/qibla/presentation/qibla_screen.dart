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

/// Qibla compass screen with true-north magnetic declination correction,
/// calibration guidance, and degree-only fallback when no sensor exists.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  void _openCityPicker(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CityPickerScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final location = ref.watch(locationControllerProvider).activeLocation;

    if (location == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.navQibla),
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
                      Icons.explore_outlined,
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
                      l10n.qiblaNoLocationSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: themeColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: AppTokens.spaceMd),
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
        ),
      );
    }

    final qiblaBearing = QiblaCalculator.calculateQiblaBearing(
      latitude: location.latitude,
      longitude: location.longitude,
    );
    final declination = ref
        .read(magneticDeclinationServiceProvider)
        .getDeclinationDegrees(
          latitude: location.latitude,
          longitude: location.longitude,
        );
    final compassStream = ref.watch(compassServiceProvider).readings;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navQibla),
        actions: [
          IconButton(
            onPressed: () => _openCityPicker(context),
            tooltip: l10n.locationPickerTitle,
            icon: const Icon(Icons.location_on_outlined),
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
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            children: [
              if (hasSensorError)
                Card(
                  key: const Key('qibla_no_sensor_card'),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppTokens.cardBorderRadius,
                    side: BorderSide(color: themeColors.accentOrnament),
                  ),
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTokens.spaceMd,
                    ),
                    child: _QiblaCompassDial(
                      key: const Key('qibla_compass_dial'),
                      northLabel: l10n.qiblaNorthShort,
                      trueHeadingDegrees: trueHeading ?? 0,
                      qiblaBearingDegrees: qiblaBearing,
                      hasReading: reading != null,
                      isAligned: isAligned,
                    ),
                  ),
                ),
              const SizedBox(height: AppTokens.spaceMd),
              Card(
                key: const Key('qibla_bearing_card'),
                shape: RoundedRectangleBorder(
                  borderRadius: AppTokens.cardBorderRadius,
                  side: isAligned
                      ? BorderSide(
                          color: themeColors.accentOrnament,
                          width: 2.0,
                        )
                      : BorderSide.none,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceLg),
                  child: Column(
                    children: [
                      Text(
                        location.country.isEmpty
                            ? location.cityName
                            : '${location.cityName}, ${location.country}',
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Text(
                        '${qiblaBearing.toStringAsFixed(1)}°',
                        key: const Key('qibla_bearing_value'),
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: AppTokens.spaceXs),
                      Text(
                        l10n.qiblaBearingLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Text(
                        '${l10n.qiblaDeclinationLabel}: ${declination >= 0 ? '+' : ''}${declination.toStringAsFixed(1)}°',
                        key: const Key('qibla_declination_value'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: themeColors.mutedText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (isAligned) ...[
                        const SizedBox(height: AppTokens.spaceMd),
                        Container(
                          key: const Key('qibla_aligned_badge'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.spaceMd,
                            vertical: AppTokens.spaceSm,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: AppTokens.cardBorderRadius,
                          ),
                          child: Text(
                            l10n.qiblaAlignedLabel,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (needsCalibration) ...[
                const SizedBox(height: AppTokens.spaceMd),
                Card(
                  key: const Key('qibla_calibration_warning'),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppTokens.cardBorderRadius,
                    side: BorderSide(color: themeColors.accentOrnament),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.spaceMd),
                    child: Row(
                      children: [
                        Icon(
                          Icons.screen_rotation_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: AppTokens.spaceSm),
                        Expanded(
                          child: Text(
                            l10n.qiblaCalibrationWarning,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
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
  });

  final String northLabel;
  final double trueHeadingDegrees;
  final double qiblaBearingDegrees;
  final bool hasReading;
  final bool isAligned;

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
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: dialRotationRadians,
            child: Container(
              width: 232,
              height: 232,
              decoration: BoxDecoration(
                color: themeColors.card,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isAligned
                      ? theme.colorScheme.primary
                      : themeColors.accentOrnament,
                  width: isAligned ? 3.0 : 2.0,
                ),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppTokens.spaceSm),
                  child: Text(
                    northLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Transform.rotate(
            angle: qiblaRotationRadians,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.navigation,
                  size: 64,
                  color: isAligned
                      ? theme.colorScheme.primary
                      : themeColors.accentOrnament,
                ),
                const SizedBox(height: 44),
              ],
            ),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
