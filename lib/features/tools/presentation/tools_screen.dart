import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Placeholder tools hub screen for Phase 1 listing planned MVP tools.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    final tools = <(IconData, String)>[
      (Icons.touch_app_outlined, l10n.toolsDhikr),
      (Icons.calendar_month_outlined, l10n.toolsMonthlySchedule),
      (Icons.event_outlined, l10n.toolsHolyDays),
      (Icons.luggage_outlined, l10n.toolsTravel),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navTools),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppTokens.spaceXs,
              bottom: AppTokens.spaceMd,
            ),
            child: Text(
              l10n.toolsPlaceholderSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ),
          for (var i = 0; i < tools.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTokens.spaceSm),
            Card(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                ),
                child: ListTile(
                  leading: Icon(
                    tools[i].$1,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(tools[i].$2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
