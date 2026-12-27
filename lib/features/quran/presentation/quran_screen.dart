import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/quran/presentation/quran_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Quran tab displaying Continue / Bookmark cards and the offline surah list.
class QuranScreen extends ConsumerWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final summariesAsync = ref.watch(quranSummariesProvider);
    final readerPrefs = ref.watch(quranReaderPreferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navQuran),
      ),
      body: summariesAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, _) => AppErrorView(
          details: error.toString(),
          onRetry: () => ref.invalidate(quranSummariesProvider),
        ),
        data: (summaries) {
          if (summaries.isEmpty) {
            return AppEmptyView(
              key: const Key('quran_empty_state'),
              icon: Icons.menu_book_outlined,
              title: l10n.quranEmptyTitle,
              subtitle: l10n.quranEmptySubtitle,
            );
          }

          return ListView(
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            children: [
              if (readerPrefs.lastRead != null) ...[
                Card(
                  key: const Key('quran_continue_card'),
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppTokens.cardBorderRadius,
                    side: BorderSide(color: themeColors.accentOrnament),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppTokens.minTouchTarget,
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.play_circle_outline,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(l10n.quranContinueTitle),
                      subtitle: Text(
                        l10n.quranSurahPosition(
                          readerPrefs.lastRead!.surahNumber.toString(),
                          readerPrefs.lastRead!.ayahNumber.toString(),
                        ),
                        style: TextStyle(color: themeColors.mutedText),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go(
                        AppRoutes.quranSurah(
                          readerPrefs.lastRead!.surahNumber,
                          ayahNumber: readerPrefs.lastRead!.ayahNumber,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.spaceSm),
              ],
              if (readerPrefs.bookmarks.isNotEmpty) ...[
                for (var b = 0; b < readerPrefs.bookmarks.length; b++) ...[
                  if (b > 0) const SizedBox(height: AppTokens.spaceXs),
                  Card(
                    key: b == 0
                        ? const Key('quran_bookmark_card')
                        : Key(
                            'quran_bookmark_card_${readerPrefs.bookmarks[b].surahNumber}_${readerPrefs.bookmarks[b].ayahNumber}',
                          ),
                    clipBehavior: Clip.antiAlias,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      child: ListTile(
                        leading: Icon(
                          Icons.bookmark_outline,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(l10n.quranBookmarkTitle),
                        subtitle: Text(
                          l10n.quranSurahPosition(
                            readerPrefs.bookmarks[b].surahNumber.toString(),
                            readerPrefs.bookmarks[b].ayahNumber.toString(),
                          ),
                          style: TextStyle(color: themeColors.mutedText),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go(
                          AppRoutes.quranSurah(
                            readerPrefs.bookmarks[b].surahNumber,
                            ayahNumber: readerPrefs.bookmarks[b].ayahNumber,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppTokens.spaceMd),
              ],
              for (var i = 0; i < summaries.length; i++) ...[
                if (i > 0) const SizedBox(height: AppTokens.spaceSm),
                Card(
                  key: Key('quran_surah_tile_${summaries[i].number}'),
                  clipBehavior: Clip.antiAlias,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppTokens.minTouchTarget,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            theme.colorScheme.primary.withValues(alpha: 0.12),
                        foregroundColor: theme.colorScheme.primary,
                        child: Text(summaries[i].number.toString()),
                      ),
                      title: Text(summaries[i].localizedName(localeCode)),
                      subtitle: Text(
                        l10n.quranAyahCount(summaries[i].ayahCount.toString()),
                        style: TextStyle(color: themeColors.mutedText),
                      ),
                      trailing: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          summaries[i].nameArabic,
                          style: AppTheme.arabicTextStyle(
                            fontSize: 20,
                            height: 1.4,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      onTap: () => context.go(
                        AppRoutes.quranSurah(summaries[i].number),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
