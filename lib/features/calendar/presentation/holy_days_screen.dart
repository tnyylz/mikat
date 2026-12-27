import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/utils/date_formatters.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/calendar/data/holy_days_repository.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Displays verified religious days from `holy_days.json`.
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
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTokens.spaceSm),
            itemBuilder: (context, index) {
              final item = items[index];
              final parsed = item.parsedDate;
              final formattedDate = parsed == null
                  ? item.dateIso
                  : AppDateFormatters.formatGregorianDate(
                      parsed,
                      localeCode: localeCode,
                    );

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.localizedTitle(localeCode),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppTokens.spaceXs),
                      Text(
                        formattedDate,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                      if (item.source.isNotEmpty) ...[
                        const SizedBox(height: AppTokens.spaceXs),
                        Text(
                          item.source,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: themeColors.mutedText,
                          ),
                        ),
                      ],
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
