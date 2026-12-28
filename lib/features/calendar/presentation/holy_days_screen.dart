import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/utils/date_formatters.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/calendar/data/holy_days_repository.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Stitch-styled religious days list loaded from `holy_days.json`.
class HolyDaysScreen extends ConsumerWidget {
  const HolyDaysScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final holyDaysAsync = ref.watch(holyDaysListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.toolsHolyDays),
      ),
      body: holyDaysAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, _) => AppErrorView(
          details: error.toString(),
          onRetry: () => ref.invalidate(holyDaysListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return AppEmptyView(
              key: const Key('holy_days_empty_state'),
              icon: Icons.event_outlined,
              title: l10n.holyDaysEmptyTitle,
              subtitle: l10n.holyDaysEmptySubtitle,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              AppTokens.spaceSm,
              AppTokens.spaceLg,
              112,
            ),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTokens.gutter),
            itemBuilder: (context, index) {
              final item = items[index];
              final parsed = item.parsedDate;
              final formattedDate = parsed == null
                  ? item.dateIso
                  : AppDateFormatters.formatGregorianDate(
                      parsed,
                      localeCode: localeCode,
                    );
              final hijriDate = parsed == null
                  ? ''
                  : AppDateFormatters.formatHijriDate(parsed, l10n: l10n);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.emerald.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.nights_stay_outlined,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const Spacer(),
                          if (hijriDate.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: themeColors.champagneSurface,
                                borderRadius: AppTokens.pillBorderRadius,
                                border: Border.all(
                                  color: themeColors.champagneBorder,
                                ),
                              ),
                              child: Text(
                                hijriDate,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Text(
                        item.localizedTitle(localeCode),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppTokens.spaceXs),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formattedDate,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (item.source.isNotEmpty)
                            Flexible(
                              child: Text(
                                item.source,
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: themeColors.mutedText,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
