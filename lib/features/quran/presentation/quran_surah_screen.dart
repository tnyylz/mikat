import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/quran/domain/quran_preferences.dart';
import 'package:mikat/features/quran/presentation/quran_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Surah reading screen with RTL Arabic text, font sizing, translation toggle,
/// last-read tracking, auto-scroll to saved position, and verse bookmarking.
class QuranSurahScreen extends ConsumerStatefulWidget {
  const QuranSurahScreen({
    super.key,
    required this.surahNumber,
  });

  final int surahNumber;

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
      if (!mounted || !_scrollController.hasClients) return;

      final visibleContext = _ayahKeys[targetAyahNumber]?.currentContext;
      if (visibleContext != null) {
        Scrollable.ensureVisible(
          visibleContext,
          alignment: 0.12,
          duration: const Duration(milliseconds: 220),
        );
        return;
      }

      if (totalAyahs <= 1) return;
      final estimatedOffset =
          ((targetAyahNumber - 1) / totalAyahs) *
              _scrollController.position.maxScrollExtent;
      _scrollController.jumpTo(
        estimatedOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
      );

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ctx = _ayahKeys[targetAyahNumber]?.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.12,
            duration: const Duration(milliseconds: 180),
          );
        }
      });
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
          data: (surah) => Text(
            surah?.summary.localizedName(localeCode) ??
                l10n.navQuran,
          ),
          orElse: () => Text(l10n.navQuran),
        ),
        actions: [
          IconButton(
            key: const Key('quran_font_decrease'),
            onPressed: prefsController.decreaseFontSize,
            tooltip: l10n.quranDecreaseFont,
            icon: const Icon(Icons.text_decrease),
          ),
          IconButton(
            key: const Key('quran_font_increase'),
            onPressed: prefsController.increaseFontSize,
            tooltip: l10n.quranIncreaseFont,
            icon: const Icon(Icons.text_increase),
          ),
          IconButton(
            key: const Key('quran_translation_toggle'),
            onPressed: prefsController.toggleTranslation,
            tooltip: l10n.quranToggleTranslation,
            icon: Icon(
              readerPrefs.showTranslation
                  ? Icons.translate
                  : Icons.translate_outlined,
              color: readerPrefs.showTranslation
                  ? theme.colorScheme.primary
                  : themeColors.mutedText,
            ),
          ),
        ],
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

          final savedAyah =
              readerPrefs.lastRead?.surahNumber == widget.surahNumber
                  ? readerPrefs.lastRead!.ayahNumber
                  : (readerPrefs.bookmark?.surahNumber == widget.surahNumber
                      ? readerPrefs.bookmark!.ayahNumber
                      : null);
          _scheduleInitialScroll(
            targetAyahNumber: savedAyah,
            totalAyahs: surah.ayahs.length,
          );

          return ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.all(AppTokens.spaceMd),
            itemCount: surah.ayahs.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTokens.spaceSm),
            itemBuilder: (context, index) {
              final ayah = surah.ayahs[index];
              final ayahKey = _ayahKeys.putIfAbsent(
                ayah.ayahNumber,
                GlobalKey.new,
              );
              final position = QuranReadingPosition(
                surahNumber: ayah.surahNumber,
                ayahNumber: ayah.ayahNumber,
              );
              final isBookmarked = readerPrefs.bookmark == position;
              final isLastRead = readerPrefs.lastRead == position;
              final translation = ayah.translationForLocale(localeCode);

              return KeyedSubtree(
                key: ayahKey,
                child: Card(
                key: Key('quran_ayah_card_${ayah.ayahNumber}'),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: AppTokens.cardBorderRadius,
                  side: isLastRead
                      ? BorderSide(
                          color: themeColors.accentOrnament,
                          width: 2.0,
                        )
                      : BorderSide.none,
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
                                horizontal: AppTokens.spaceSm,
                                vertical: AppTokens.spaceXs,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.12),
                                borderRadius: AppTokens.cardBorderRadius,
                              ),
                              child: Text(
                                '${ayah.ayahNumber}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              key: Key(
                                'quran_bookmark_ayah_${ayah.ayahNumber}',
                              ),
                              onPressed: () => prefsController.toggleBookmark(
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
                            key: Key('quran_translation_${ayah.ayahNumber}'),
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
          );
        },
      ),
    );
  }
}
