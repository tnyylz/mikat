import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/quran/domain/quran_models.dart';
import 'package:mikat/features/quran/presentation/quran_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

enum _QuranFilter { all, bookmarks }

/// Stitch-styled Quran Explorer displaying Continue / Bookmarks, search, and
/// 114 surahs with diamond number medallions.
class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  _QuranFilter _filter = _QuranFilter.all;
  bool _searching = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final summariesAsync = ref.watch(quranSummariesProvider);
    final readerPrefs = ref.watch(quranReaderPreferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                key: const Key('quran_search_field'),
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.locationSearchHint,
                  border: InputBorder.none,
                ),
                onChanged: (value) => setState(() => _query = value),
              )
            : Text(l10n.navQuran),
        actions: [
          IconButton(
            key: const Key('quran_search_toggle'),
            onPressed: () {
              setState(() {
                _searching = !_searching;
                if (!_searching) _query = '';
              });
            },
            icon: Icon(_searching ? Icons.close : Icons.search),
          ),
        ],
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

          final normalizedQuery = _query.trim().toLowerCase();
          final filteredSummaries = summaries.where((s) {
            if (_filter == _QuranFilter.bookmarks) {
              final hasBm = readerPrefs.bookmarks.any(
                (b) => b.surahNumber == s.number,
              );
              if (!hasBm) return false;
            }
            if (normalizedQuery.isEmpty) return true;
            return s.nameTr.toLowerCase().contains(normalizedQuery) ||
                s.nameEn.toLowerCase().contains(normalizedQuery) ||
                s.number.toString() == normalizedQuery;
          }).toList(growable: false);

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              AppTokens.spaceSm,
              AppTokens.spaceLg,
              112,
            ),
            children: [
              // Filter pills matching Stitch Al-Quran Explorer
              Row(
                children: [
                  _FilterPill(
                    label: l10n.navQuran,
                    selected: _filter == _QuranFilter.all,
                    onTap: () => setState(() => _filter = _QuranFilter.all),
                  ),
                  const SizedBox(width: AppTokens.spaceSm),
                  _FilterPill(
                    label: '${l10n.quranBookmarkTitle} (${readerPrefs.bookmarks.length})',
                    selected: _filter == _QuranFilter.bookmarks,
                    onTap: () =>
                        setState(() => _filter = _QuranFilter.bookmarks),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.spaceMd),

              if (readerPrefs.lastRead != null) ...[
                Card(
                  key: const Key('quran_continue_card'),
                  clipBehavior: Clip.antiAlias,
                  color: AppColors.emerald.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppTokens.cardBorderRadius,
                    side: BorderSide(
                      color: AppColors.emerald.withValues(alpha: 0.45),
                    ),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.emerald,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.lightText,
                      ),
                    ),
                    title: Text(l10n.quranContinueTitle),
                    subtitle: Text(
                      l10n.quranSurahPosition(
                        readerPrefs.lastRead!.surahNumber.toString(),
                        readerPrefs.lastRead!.ayahNumber.toString(),
                      ),
                      style: TextStyle(color: theme.colorScheme.primary),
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
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: themeColors.iconWell,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.bookmark,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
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
                ],
                const SizedBox(height: AppTokens.spaceMd),
              ],

              for (var i = 0; i < filteredSummaries.length; i++) ...[
                if (i > 0) const SizedBox(height: AppTokens.spaceSm),
                _SurahExplorerRow(
                  key: Key('quran_surah_tile_${filteredSummaries[i].number}'),
                  summary: filteredSummaries[i],
                  localeCode: localeCode,
                  isHighlighted: filteredSummaries[i].number == 1,
                  onTap: () => context.go(
                    AppRoutes.quranSurah(filteredSummaries[i].number),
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: AppTokens.pillBorderRadius,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.emerald : AppColors.lightText)
              : themeColors.iconWell,
          borderRadius: AppTokens.pillBorderRadius,
          border: Border.all(
            color: selected ? Colors.transparent : themeColors.border,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected
                ? (isDark ? AppColors.lightText : Colors.white)
                : themeColors.mutedText,
          ),
        ),
      ),
    );
  }
}

class _SurahExplorerRow extends StatelessWidget {
  const _SurahExplorerRow({
    super.key,
    required this.summary,
    required this.localeCode,
    required this.isHighlighted,
    required this.onTap,
  });

  final QuranSurahSummary summary;
  final String localeCode;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Material(
      color: themeColors.card,
      borderRadius: AppTokens.cardBorderRadius,
      child: InkWell(
        borderRadius: AppTokens.cardBorderRadius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spaceMd,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            borderRadius: AppTokens.cardBorderRadius,
            border: Border.all(color: themeColors.border),
          ),
          child: Row(
            children: [
              // Rotated diamond medallion matching Stitch Al-Quran Explorer
              Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? AppColors.emerald.withValues(alpha: 0.25)
                        : themeColors.iconWell,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Transform.rotate(
                    angle: -math.pi / 4,
                    child: Center(
                      child: Text(
                        summary.number.toString(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.localizedName(localeCode),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: themeColors.iconWell,
                        borderRadius: AppTokens.pillBorderRadius,
                      ),
                      child: Text(
                        l10n.quranAyahCount(summary.ayahCount.toString()),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  summary.nameArabic,
                  style: AppTheme.arabicTextStyle(
                    fontSize: 22,
                    height: 1.4,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
