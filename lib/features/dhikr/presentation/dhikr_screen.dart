import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/features/dhikr/domain/dhikr_state.dart';
import 'package:mikat/features/dhikr/presentation/dhikr_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Ad-free Dhikr counter screen with large tap area, 33/99/free targets,
/// optional vibration, and reset confirmation.
class DhikrScreen extends ConsumerWidget {
  const DhikrScreen({super.key});

  String _targetLabel(DhikrTarget target, AppLocalizations l10n) {
    switch (target) {
      case DhikrTarget.thirtyThree:
        return '33';
      case DhikrTarget.ninetyNine:
        return '99';
      case DhikrTarget.free:
        return l10n.dhikrTargetFree;
    }
  }

  Future<void> _confirmReset(
    BuildContext context,
    AppLocalizations l10n,
    DhikrController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.dhikrResetDialogTitle),
        content: Text(l10n.dhikrResetDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const Key('dhikr_reset_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.dhikrResetAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.reset();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final state = ref.watch(dhikrControllerProvider);
    final controller = ref.read(dhikrControllerProvider.notifier);

    final targetLimit = state.target.limit;
    final targetReached = targetLimit != null && state.count >= targetLimit;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.toolsDhikr),
        actions: [
          IconButton(
            key: const Key('dhikr_reset_button'),
            onPressed: state.count == 0
                ? null
                : () => _confirmReset(context, l10n, controller),
            tooltip: l10n.dhikrResetAction,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        child: Column(
          children: [
            Wrap(
              spacing: AppTokens.spaceSm,
              children: [
                for (final target in DhikrTarget.values)
                  ChoiceChip(
                    key: Key('dhikr_target_${target.name}'),
                    label: Text(_targetLabel(target, l10n)),
                    selected: state.target == target,
                    onSelected: (_) => controller.setTarget(target),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Expanded(
              child: Center(
                child: Material(
                  color: themeColors.card,
                  shape: CircleBorder(
                    side: BorderSide(
                      color: targetReached
                          ? themeColors.accentOrnament
                          : theme.colorScheme.primary,
                      width: targetReached ? 3.0 : 2.0,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const Key('dhikr_tap_area'),
                    customBorder: const CircleBorder(),
                    onTap: controller.increment,
                    child: SizedBox(
                      width: 240,
                      height: 240,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${state.count}',
                            key: const Key('dhikr_count_text'),
                            style: theme.textTheme.displayLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          if (targetLimit != null) ...[
                            const SizedBox(height: AppTokens.spaceXs),
                            Text(
                              '/ $targetLimit',
                              style: theme.textTheme.titleMedium?.copyWith(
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
            ),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                ),
                child: SwitchListTile(
                  key: const Key('dhikr_vibration_switch'),
                  title: Text(l10n.dhikrVibration),
                  value: state.vibrationEnabled,
                  onChanged: controller.setVibrationEnabled,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
