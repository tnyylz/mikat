import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/quran/presentation/quran_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Surah reading screen with RTL Arabic text, font sizing, translation toggle,
/// last-read tracking, auto-scroll to saved position, and verse bookmarking.
class QuranSurahScreen extends ConsumerStatefulWidget {
  const QuranSurahScreen({
    super.key,
    required this.surahNumber,
    this.initialAyahNumber,
  });

  final int surahNumber;
  final int? initialAyahNumber;

  @override
  ConsumerState<QuranSurahScreen> createState() => _QuranSurahScreenState();
}

class _QuranSurahScreenState extends ConsumerState<QuranSurahScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = <int, GlobalKey>{};
  bool _didInitialScroll = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scheduleInitialScroll({
    required int? targetAyahNumber,
    required int totalAyahs,
  }) {
    if (_didInitialScroll || targetAyahNumber == null || targetAyahNumber <= 1) {
      return;
    }
    _didInitialScroll = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollAttempt(
        targetAyahNumber: targetAyahNumber,
        totalAyahs: totalAyahs,
        remainingAttempts: 4,
      );
    });
  }

  void _scrollAttempt({
    required int targetAyahNumber,
    required int totalAyahs,
    required int remainingAttempts,
  }) {
    if (!mounted || !_scrollController.hasClients) return;

    final visibleContext = _ayahKeys[targetAyahNumber]?.currentContext;
    if (visibleContext != null) {
      Scrollable.ensureVisible(
        visibleContext,
        alignment: 0.12,
        duration: const Duration(milliseconds: 200),
      );
      return;
    }

    if (remainingAttempts <= 0 || totalAyahs <= 1) return;

    final maxExtent = _scrollController.position.maxScrollExtent;
    final estimatedOffset = ((targetAyahNumber - 1) / totalAyahs) * maxExtent;
    _scrollController.jumpTo(estimatedOffset.clamp(0.0, maxExtent));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollAttempt(
        targetAyahNumber: targetAyahNumber,
        totalAyahs: totalAyahs,
        remainingAttempts: remainingAttempts - 1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final surahAsync = ref.watch(quranSurahProvider(widget.surahNumber));
    final readerPrefs = ref.watch(quranReaderPreferencesProvider);
    final prefsController = ref.read(quranReaderPreferencesProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: surahAsync.maybeWhen(
          data: (surah) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                surah?.summary.localizedName(localeCode) ?? l10n.navQuran,
              ),
              if (surah != null)
                Text(
                  l10n.quranAyahCount(surah.ayahs.length.toString()),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
            ],
          ),
          orElse: () => Text(l10n.navQuran),
        ),
      ),
      body: surahAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, _) => AppErrorView(
          details: error.toString(),
          onRetry: () => ref.invalidate(quranSurahProvider(widget.surahNumber)),
        ),
        data: (surah) {
          if (surah == null || surah.ayahs.isEmpty) {
            return AppEmptyView(
              key: const Key('quran_surah_not_found'),
              icon: Icons.menu_book_outlined,
              title: l10n.quranSurahNotFound,
              subtitle: l10n.quranEmptySubtitle,
            );
          }

          final savedAyah = widget.initialAyahNumber ??
              readerPrefs.lastReadAyahForSurah(widget.surahNumber) ??
              readerPrefs.firstBookmarkForSurah(widget.surahNumber)?.ayahNumber;
          _scheduleInitialScroll(
            targetAyahNumber: savedAyah,
            totalAyahs: surah.ayahs.length,
          );

          final showBismillah =
              widget.surahNumber != 1 && widget.surahNumber != 9;

          return Column(
            children: [
              // Stitch reader control bar (A- / A+ + Translation switch)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.spaceLg,
                  AppTokens.spaceXs,
                  AppTokens.spaceLg,
                  AppTokens.spaceSm,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceMd,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: themeColors.card,
                    borderRadius: AppTokens.pillBorderRadius,
                    border: Border.all(color: themeColors.border),
                    boxShadow: AppTokens.softShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withValues(alpha: 0.14),
                          borderRadius: AppTokens.pillBorderRadius,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: const Key('quran_font_decrease'),
                              onPressed: prefsController.decreaseFontSize,
                              tooltip: l10n.quranDecreaseFont,
                              icon: const Icon(Icons.text_decrease, size: 20),
                            ),
                            IconButton(
                              key: const Key('quran_font_increase'),
                              onPressed: prefsController.increaseFontSize,
                              tooltip: l10n.quranIncreaseFont,
                              icon: const Icon(Icons.text_increase, size: 20),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l10n.quranToggleTranslation,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: themeColors.mutedText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: AppTokens.spaceSm),
                      Switch(
                        key: const Key('quran_translation_toggle'),
                        value: readerPrefs.showTranslation,
                        onChanged: (_) => prefsController.toggleTranslation(),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.spaceLg,
                    AppTokens.spaceSm,
                    AppTokens.spaceLg,
                    112,
                  ),
                  itemCount: surah.ayahs.length + (showBismillah ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTokens.gutter),
                  itemBuilder: (context, rawIndex) {
                    if (showBismillah && rawIndex == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppTokens.spaceMd,
                        ),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                            textAlign: TextAlign.center,
                            style: AppTheme.arabicTextStyle(
                              fontSize: readerPrefs.arabicFontSize,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    }

                    final index = showBismillah ? rawIndex - 1 : rawIndex;
                    final ayah = surah.ayahs[index];
                    final ayahKey = _ayahKeys.putIfAbsent(
                      ayah.ayahNumber,
                      GlobalKey.new,
                    );
                    final isBookmarked = readerPrefs.isBookmarked(
                      ayah.surahNumber,
                      ayah.ayahNumber,
                    );
                    final isLastRead =
                        readerPrefs.lastReadAyahForSurah(ayah.surahNumber) ==
                            ayah.ayahNumber;
                    final translation = ayah.translationForLocale(localeCode);

                    return KeyedSubtree(
                      key: ayahKey,
                      child: Card(
                        key: Key('quran_ayah_card_${ayah.ayahNumber}'),
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppTokens.cardBorderRadius,
                          side: isLastRead
                              ? const BorderSide(
                                  color: AppColors.emerald,
                                  width: 2.0,
                                )
                              : BorderSide(color: themeColors.border),
                        ),
                        child: InkWell(
                          onTap: () => prefsController.saveLastRead(
                            ayah.surahNumber,
                            ayah.ayahNumber,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppTokens.spaceMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.emerald
                                            .withValues(alpha: 0.16),
                                        borderRadius:
                                            AppTokens.pillBorderRadius,
                                      ),
                                      child: Text(
                                        '${ayah.surahNumber}:${ayah.ayahNumber}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      key: Key(
                                        'quran_bookmark_ayah_${ayah.ayahNumber}',
                                      ),
                                      onPressed: () =>
                                          prefsController.toggleBookmark(
                                        ayah.surahNumber,
                                        ayah.ayahNumber,
                                      ),
                                      tooltip: l10n.quranBookmarkTooltip,
                                      icon: Icon(
                                        isBookmarked
                                            ? Icons.bookmark
                                            : Icons.bookmark_outline,
                                        color: isBookmarked
                                            ? theme.colorScheme.primary
                                            : themeColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppTokens.spaceSm),
                                Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: Text(
                                    ayah.arabicText,
                                    key: Key('quran_arabic_${ayah.ayahNumber}'),
                                    textAlign: TextAlign.right,
                                    style: AppTheme.arabicTextStyle(
                                      fontSize: readerPrefs.arabicFontSize,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                if (readerPrefs.showTranslation &&
                                    translation != null &&
                                    translation.isNotEmpty) ...[
                                  const SizedBox(height: AppTokens.spaceMd),
                                  Text(
                                    translation,
                                    key: Key(
                                      'quran_translation_${ayah.ayahNumber}',
                                    ),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: themeColors.mutedText,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
