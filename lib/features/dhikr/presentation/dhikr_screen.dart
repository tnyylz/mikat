import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/features/dhikr/domain/dhikr_state.dart';
import 'package:mikat/features/dhikr/presentation/dhikr_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Stitch-styled Smart Dhikr counter with circular progress ring, target pill,
/// header haptic toggle, and clean reset confirmation modal.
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
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final themeColors = theme.extension<AppThemeColors>()!;
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: AppTokens.cardBorderRadiusLg,
          ),
          icon: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: theme.colorScheme.error.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.refresh,
              color: theme.colorScheme.error,
            ),
          ),
          title: Text(
            l10n.dhikrResetDialogTitle,
            textAlign: TextAlign.center,
          ),
          content: Text(
            l10n.dhikrResetDialogBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: themeColors.mutedText,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const Key('dhikr_reset_confirm'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: AppColors.lightText,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.dhikrResetAction),
            ),
          ],
        );
      },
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
    final progress = targetLimit == null
        ? 1.0
        : (state.count / targetLimit).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.toolsDhikr),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTokens.spaceSm),
            child: Container(
              padding: const EdgeInsets.only(left: 12, right: 4),
              decoration: BoxDecoration(
                color: themeColors.card,
                borderRadius: AppTokens.pillBorderRadius,
                border: Border.all(color: themeColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.vibration,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.dhikrVibration,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Switch(
                    key: const Key('dhikr_vibration_switch'),
                    value: state.vibrationEnabled,
                    onChanged: controller.setVibrationEnabled,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          AppTokens.spaceMd,
          AppTokens.spaceLg,
          AppTokens.spaceMd,
        ),
        child: Column(
          children: [
            // Stitch pill target selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.emerald.withValues(alpha: 0.12),
                borderRadius: AppTokens.pillBorderRadius,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final target in DhikrTarget.values)
                    InkWell(
                      key: Key('dhikr_target_${target.name}'),
                      borderRadius: AppTokens.pillBorderRadius,
                      onTap: () => controller.setTarget(target),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: state.target == target
                              ? AppColors.emerald
                              : Colors.transparent,
                          borderRadius: AppTokens.pillBorderRadius,
                        ),
                        child: Text(
                          _targetLabel(target, l10n),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: state.target == target
                                ? AppColors.lightText
                                : themeColors.mutedText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.spaceLg),

            Expanded(
              child: Center(
                child: SizedBox(
                  width: 256,
                  height: 256,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(256, 256),
                        painter: _DhikrRingPainter(
                          progress: progress,
                          trackColor: themeColors.border,
                          progressColor: AppColors.emerald,
                        ),
                      ),
                      Material(
                        color: themeColors.card,
                        shape: const CircleBorder(),
                        elevation: 0,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: const Key('dhikr_tap_area'),
                          customBorder: const CircleBorder(),
                          onTap: controller.increment,
                          child: SizedBox(
                            width: 214,
                            height: 214,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.emerald
                                        .withValues(alpha: 0.16),
                                    borderRadius: AppTokens.pillBorderRadius,
                                  ),
                                  child: Text(
                                    l10n.toolsDhikr,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppTokens.spaceSm),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      '${state.count}',
                                      key: const Key('dhikr_count_text'),
                                      style: theme.textTheme.displayMedium
                                          ?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w400,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    if (targetLimit != null) ...[
                                      const SizedBox(width: 4),
                                      Text(
                                        '/ $targetLimit',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                          color: themeColors.mutedText,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            OutlinedButton.icon(
              key: const Key('dhikr_reset_button'),
              onPressed: state.count == 0
                  ? null
                  : () => _confirmReset(context, l10n, controller),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.dhikrResetAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _DhikrRingPainter extends CustomPainter {
  const _DhikrRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = progressColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DhikrRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
