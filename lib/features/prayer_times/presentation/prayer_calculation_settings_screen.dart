import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Allows configuring calculation method, Asr school, and ±30 min adjustments.
class PrayerCalculationSettingsScreen extends ConsumerWidget {
  const PrayerCalculationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final settings = ref.watch(prayerSettingsControllerProvider);
    final controller = ref.read(prayerSettingsControllerProvider.notifier);
    final location = ref.watch(locationControllerProvider).activeLocation;
    final effectiveMethod =
        settings.effectiveMethod(countryCode: location?.countryCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsCalculation),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        children: [
          _SectionLabel(label: l10n.calcAsrSection),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _SelectableRow(
                  key: const Key('asr_option_standard'),
                  label: l10n.calcAsrStandard,
                  selected:
                      settings.asrJurisprudence == AsrJurisprudence.standard,
                  onTap: () =>
                      controller.setAsrJurisprudence(AsrJurisprudence.standard),
                ),
                Divider(
                  height: 1,
                  indent: AppTokens.spaceMd,
                  endIndent: AppTokens.spaceMd,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
                _SelectableRow(
                  key: const Key('asr_option_hanafi'),
                  label: l10n.calcAsrHanafi,
                  selected:
                      settings.asrJurisprudence == AsrJurisprudence.hanafi,
                  onTap: () =>
                      controller.setAsrJurisprudence(AsrJurisprudence.hanafi),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          _SectionLabel(label: l10n.calcAdjustmentsSection),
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
                  _AdjustmentRow(
                    prayer: PrayerName.values[i],
                    minutes: settings.adjustments.forPrayer(PrayerName.values[i]),
                    onChanged: (next) =>
                        controller.setAdjustment(PrayerName.values[i], next),
                  ),
                ],
                Divider(
                  height: 1,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceSm,
                    vertical: AppTokens.spaceXs,
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('adjust_reset_button'),
                      onPressed: controller.resetAdjustments,
                      child: Text(l10n.calcResetAdjustments),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          _SectionLabel(label: l10n.calcMethodSection),
          if (effectiveMethod == PrayerCalculationMethod.turkiye) ...[
            Padding(
              padding: const EdgeInsets.only(
                left: AppTokens.spaceXs,
                right: AppTokens.spaceXs,
                bottom: AppTokens.spaceSm,
              ),
              child: Text(
                l10n.calcTurkiyeApproximateNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: themeColors.mutedText,
                ),
              ),
            ),
          ],
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _SelectableRow(
                  key: const Key('method_option_auto'),
                  label: l10n.calcMethodAuto,
                  selected: settings.methodOverride == null,
                  onTap: () => controller.setMethodOverride(null),
                ),
                for (final method in PrayerCalculationMethod.values) ...[
                  Divider(
                    height: 1,
                    indent: AppTokens.spaceMd,
                    endIndent: AppTokens.spaceMd,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  ),
                  _SelectableRow(
                    key: Key('method_option_${method.name}'),
                    label: localizedMethodName(method, l10n),
                    selected: settings.methodOverride == method,
                    onTap: () => controller.setMethodOverride(method),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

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

class _SelectableRow extends StatelessWidget {
  const _SelectableRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppTokens.minTouchTarget),
      child: ListTile(
        title: Text(label),
        trailing: selected
            ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
            : null,
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}

class _AdjustmentRow extends StatelessWidget {
  const _AdjustmentRow({
    required this.prayer,
    required this.minutes,
    required this.onChanged,
  });

  final PrayerName prayer;
  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatted = minutes > 0 ? '+$minutes' : '$minutes';

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppTokens.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spaceMd,
          vertical: AppTokens.spaceXs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                localizedPrayerName(prayer, l10n),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            IconButton(
              key: Key('adjust_dec_${prayer.name}'),
              onPressed: minutes > PrayerManualAdjustments.minMinutes
                  ? () => onChanged(minutes - 1)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 64,
              child: Text(
                l10n.calcMinutesShort(formatted),
                key: Key('adjust_value_${prayer.name}'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ),
            IconButton(
              key: Key('adjust_inc_${prayer.name}'),
              onPressed: minutes < PrayerManualAdjustments.maxMinutes
                  ? () => onChanged(minutes + 1)
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
