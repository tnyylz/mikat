import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/travel/data/travel_repository.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Ad-free travel screen displaying verified travel duas and seferilik notes.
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
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            children: [
              if (content.duas.isNotEmpty) ...[
                Text(
                  l10n.travelDuasSection,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
                const SizedBox(height: AppTokens.spaceSm),
                for (var i = 0; i < content.duas.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppTokens.spaceSm),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.spaceMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            content.duas[i].localizedTitle(localeCode),
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppTokens.spaceSm),
                          Directionality(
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
                          Text(content.duas[i].localizedMeaning(localeCode)),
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
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
                const SizedBox(height: AppTokens.spaceSm),
                for (var i = 0; i < content.seferilikNotes.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppTokens.spaceSm),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.spaceMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            content.seferilikNotes[i]
                                .localizedTitle(localeCode),
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppTokens.spaceSm),
                          Text(
                            content.seferilikNotes[i].localizedBody(localeCode),
                          ),
                          if (content.seferilikNotes[i]
                              .localizedMadhabDifferences(localeCode)
                              .isNotEmpty) ...[
                            const SizedBox(height: AppTokens.spaceSm),
                            Text(
                              content.seferilikNotes[i]
                                  .localizedMadhabDifferences(localeCode),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: themeColors.mutedText,
                              ),
                            ),
                          ],
                          if (content.seferilikNotes[i].source.isNotEmpty) ...[
                            const SizedBox(height: AppTokens.spaceXs),
                            Text(
                              content.seferilikNotes[i].source,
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
            ],
          );
        },
      ),
    );
  }
}
