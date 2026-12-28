import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/travel/data/travel_repository.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Ad-free Stitch-styled travel screen displaying verified duas and seferilik
/// guidance with expandable rules cards.
class TravelScreen extends ConsumerWidget {
  const TravelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final contentAsync = ref.watch(travelContentProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.toolsTravel),
      ),
      body: contentAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, _) => AppErrorView(
          details: error.toString(),
          onRetry: () => ref.invalidate(travelContentProvider),
        ),
        data: (content) {
          if (content.isEmpty) {
            return AppEmptyView(
              key: const Key('travel_empty_state'),
              icon: Icons.luggage_outlined,
              title: l10n.travelEmptyTitle,
              subtitle: l10n.travelEmptySubtitle,
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              AppTokens.spaceSm,
              AppTokens.spaceLg,
              112,
            ),
            children: [
              if (content.duas.isNotEmpty) ...[
                Text(
                  l10n.travelDuasSection,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTokens.gutter),
                for (var i = 0; i < content.duas.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppTokens.gutter),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.spaceMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.emerald.withValues(alpha: 0.16),
                                borderRadius: AppTokens.pillBorderRadius,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.flight_takeoff,
                                    size: 14,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      content.duas[i]
                                          .localizedTitle(localeCode),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppTokens.spaceMd),
                          Container(
                            padding: const EdgeInsets.all(AppTokens.spaceMd),
                            decoration: BoxDecoration(
                              color: AppColors.emerald.withValues(alpha: 0.08),
                              borderRadius: AppTokens.cardBorderRadius,
                            ),
                            child: Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(
                                content.duas[i].arabicText,
                                textAlign: TextAlign.right,
                                style: AppTheme.arabicTextStyle(
                                  fontSize: 22,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                          if (content.duas[i].transliteration.isNotEmpty) ...[
                            const SizedBox(height: AppTokens.spaceSm),
                            Text(
                              content.duas[i].transliteration,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: themeColors.mutedText,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppTokens.spaceSm),
                          Text(
                            content.duas[i].localizedMeaning(localeCode),
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (content.duas[i].source.isNotEmpty) ...[
                            const SizedBox(height: AppTokens.spaceXs),
                            Text(
                              content.duas[i].source,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: themeColors.mutedText,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
              if (content.seferilikNotes.isNotEmpty) ...[
                const SizedBox(height: AppTokens.spaceLg),
                Text(
                  l10n.travelSeferilikSection,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTokens.gutter),
                for (var i = 0; i < content.seferilikNotes.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppTokens.gutter),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Theme(
                      data: theme.copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        initiallyExpanded: i == 0,
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.schedule,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          content.seferilikNotes[i].localizedTitle(localeCode),
                          style: theme.textTheme.titleMedium,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          AppTokens.spaceMd,
                          0,
                          AppTokens.spaceMd,
                          AppTokens.spaceMd,
                        ),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              content.seferilikNotes[i]
                                  .localizedBody(localeCode),
                            ),
                          ),
                          if (content.seferilikNotes[i]
                              .localizedMadhabDifferences(localeCode)
                              .isNotEmpty) ...[
                            const SizedBox(height: AppTokens.spaceSm),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                content.seferilikNotes[i]
                                    .localizedMadhabDifferences(localeCode),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: themeColors.mutedText,
                                ),
                              ),
                            ),
                          ],
                          if (content.seferilikNotes[i].source.isNotEmpty) ...[
                            const SizedBox(height: AppTokens.spaceXs),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                content.seferilikNotes[i].source,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: themeColors.mutedText,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}
