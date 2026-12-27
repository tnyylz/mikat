import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/features/quran/data/ayah_share_service.dart';
import 'package:mikat/features/quran/domain/daily_ayah.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Ad-free visual card used both on Home and as the rendered PNG share image.
class DailyAyahShareCard extends StatelessWidget {
  const DailyAyahShareCard({
    super.key,
    required this.ayah,
    required this.localeCode,
  });

  final DailyAyah ayah;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Container(
      padding: const EdgeInsets.all(AppTokens.spaceLg),
      decoration: BoxDecoration(
        color: themeColors.card,
        borderRadius: AppTokens.cardBorderRadius,
        border: Border.all(color: themeColors.accentOrnament),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.homeDailyAyahTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const Spacer(),
              Text(
                '${ayah.surahNameForLocale(localeCode)} ${ayah.surahNumber}:${ayah.ayahNumber}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: themeColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.spaceMd),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              ayah.arabicText,
              textAlign: TextAlign.right,
              style: AppTheme.arabicTextStyle(
                fontSize: 22,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          Text(
            ayah.translationForLocale(localeCode),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          Row(
            children: [
              Expanded(
                child: Text(
                  ayah.sourceForLocale(localeCode),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
              ),
              Text(
                l10n.shareAyahSignature,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Home screen section wrapping [DailyAyahShareCard] with "Read surah" and
/// "Share" actions.
class DailyAyahHomeSection extends ConsumerStatefulWidget {
  const DailyAyahHomeSection({
    super.key,
    required this.ayah,
  });

  final DailyAyah ayah;

  @override
  ConsumerState<DailyAyahHomeSection> createState() =>
      _DailyAyahHomeSectionState();
}

class _DailyAyahHomeSectionState extends ConsumerState<DailyAyahHomeSection> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _sharing = false;

  Future<void> _handleShare(String localeCode) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();
      final ayah = widget.ayah;
      final shareText =
          '${ayah.translationForLocale(localeCode)} (${ayah.surahNameForLocale(localeCode)} ${ayah.surahNumber}:${ayah.ayahNumber})';

      await ref.read(ayahShareServiceProvider).shareImageBytes(
            pngBytes: pngBytes,
            fileName: 'mikat_ayah_${ayah.surahNumber}_${ayah.ayahNumber}.png',
            shareText: shareText,
          );
    } finally {
      if (mounted) {
        setState(() => _sharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;

    return Column(
      key: const Key('home_daily_ayah_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(
          key: _boundaryKey,
          child: DailyAyahShareCard(
            ayah: widget.ayah,
            localeCode: localeCode,
          ),
        ),
        const SizedBox(height: AppTokens.spaceSm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('daily_ayah_read_surah_button'),
                onPressed: () => context.go(
                  AppRoutes.quranSurah(widget.ayah.surahNumber),
                ),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(l10n.homeReadSurahAction),
              ),
            ),
            const SizedBox(width: AppTokens.spaceSm),
            Expanded(
              child: FilledButton.icon(
                key: const Key('daily_ayah_share_button'),
                onPressed: _sharing ? null : () => _handleShare(localeCode),
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.homeShareAyahAction),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
