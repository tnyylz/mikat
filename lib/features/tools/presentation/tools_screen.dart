import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/ads/mikat_banner_ad.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Tools hub listing Dhikr counter, Monthly schedule, Holy Days, and Travel.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    final tools = <({
      Key key,
      IconData icon,
      String label,
      VoidCallback? onTap,
    })>[
      (
        key: const Key('tool_card_dhikr'),
        icon: Icons.touch_app_outlined,
        label: l10n.toolsDhikr,
        onTap: () => context.go(AppRoutes.toolsDhikr),
      ),
      (
        key: const Key('tool_card_schedule'),
        icon: Icons.calendar_month_outlined,
        label: l10n.toolsMonthlySchedule,
        onTap: () => context.go(AppRoutes.toolsSchedule),
      ),
      (
        key: const Key('tool_card_holy_days'),
        icon: Icons.event_outlined,
        label: l10n.toolsHolyDays,
        onTap: () => context.go(AppRoutes.toolsHolyDays),
      ),
      (
        key: const Key('tool_card_travel'),
        icon: Icons.luggage_outlined,
        label: l10n.toolsTravel,
        onTap: () => context.go(AppRoutes.toolsTravel),
      ),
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
              key: tools[i].key,
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                ),
                child: ListTile(
                  leading: Icon(
                    tools[i].icon,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(tools[i].label),
                  trailing: tools[i].onTap != null
                      ? const Icon(Icons.chevron_right)
                      : null,
                  onTap: tools[i].onTap,
                ),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: const MikatBannerAd(),
    );
  }
}
