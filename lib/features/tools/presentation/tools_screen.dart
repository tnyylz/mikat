import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/ads/mikat_banner_ad.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Stitch-styled Tools hub listing Dhikr counter, Monthly schedule, Holy Days,
/// and Travel, with bottom banner ad.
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
      VoidCallback onTap,
    })>[
      (
        key: const Key('tool_card_qibla'),
        icon: Icons.explore_outlined,
        label: l10n.navQibla,
        onTap: () => context.push(AppRoutes.qibla),
      ),
      (
        key: const Key('tool_card_mosques'),
        icon: Icons.mosque_outlined,
        label: l10n.mosquesTitle,
        onTap: () => context.push(AppRoutes.mosques),
      ),
      (
        key: const Key('tool_card_dhikr'),
        icon: Icons.touch_app_outlined,
        label: l10n.toolsDhikr,
        onTap: () => context.push(AppRoutes.toolsDhikr),
      ),
      (
        key: const Key('tool_card_schedule'),
        icon: Icons.calendar_month_outlined,
        label: l10n.toolsMonthlySchedule,
        onTap: () => context.push(AppRoutes.toolsSchedule),
      ),
      (
        key: const Key('tool_card_holy_days'),
        icon: Icons.event_outlined,
        label: l10n.toolsHolyDays,
        onTap: () => context.push(AppRoutes.toolsHolyDays),
      ),
      (
        key: const Key('tool_card_travel'),
        icon: Icons.luggage_outlined,
        label: l10n.toolsTravel,
        onTap: () => context.push(AppRoutes.toolsTravel),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navTools),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          AppTokens.spaceSm,
          AppTokens.spaceLg,
          AppTokens.spaceLg,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.spaceMd),
            child: Text(
              l10n.toolsPlaceholderSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ),
          for (var i = 0; i < tools.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTokens.gutter),
            Card(
              key: tools[i].key,
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppTokens.minTouchTarget,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceMd,
                    vertical: 6,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      tools[i].icon,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(tools[i].label),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: themeColors.mutedText,
                  ),
                  onTap: tools[i].onTap,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppTokens.spaceLg),
          const MikatBannerAd(),
        ],
      ),
    );
  }
}
