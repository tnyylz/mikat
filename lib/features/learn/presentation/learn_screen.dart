import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/features/learn/data/learn_repository.dart';
import 'package:mikat/features/learn/domain/learn_guide.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Offline step-by-step Wudu and Prayer guide styled after Stitch's
/// `prayer_guide` layout. Uses only verified content from `learn_guides.json`.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  final ScrollController _scrollController = ScrollController();
  LearnCategory? _categoryFilter;
  String? _selectedGuideId;
  int _stepIndex = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _setStep(int nextIndex) {
    setState(() => _stepIndex = nextIndex);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final guidesAsync = ref.watch(learnGuidesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.learnTitle),
      ),
      body: guidesAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(learnGuidesProvider),
        ),
        data: (allGuides) {
          final filtered = _categoryFilter == null
              ? allGuides
              : allGuides
                  .where((g) => g.category == _categoryFilter)
                  .toList(growable: false);

          return ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceLg,
              AppTokens.spaceSm,
              AppTokens.spaceLg,
              AppTokens.spaceLg,
            ),
            children: [
              Text(
                l10n.learnSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: themeColors.mutedText,
                ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              Wrap(
                spacing: AppTokens.spaceSm,
                children: [
                  ChoiceChip(
                    key: const Key('learn_filter_all'),
                    label: Text(l10n.learnAllTab),
                    selected: _categoryFilter == null,
                    onSelected: (_) => setState(() {
                      _categoryFilter = null;
                      _selectedGuideId = null;
                      _stepIndex = 0;
                    }),
                  ),
                  ChoiceChip(
                    key: const Key('learn_filter_wudu'),
                    label: Text(l10n.learnWuduTab),
                    selected: _categoryFilter == LearnCategory.wudu,
                    onSelected: (_) => setState(() {
                      _categoryFilter = LearnCategory.wudu;
                      _selectedGuideId = null;
                      _stepIndex = 0;
                    }),
                  ),
                  ChoiceChip(
                    key: const Key('learn_filter_prayer'),
                    label: Text(l10n.learnPrayerTab),
                    selected: _categoryFilter == LearnCategory.prayer,
                    onSelected: (_) => setState(() {
                      _categoryFilter = LearnCategory.prayer;
                      _selectedGuideId = null;
                      _stepIndex = 0;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.spaceLg),
              if (filtered.isEmpty)
                Container(
                  key: const Key('learn_empty_state'),
                  padding: const EdgeInsets.all(AppTokens.spaceLg),
                  decoration: BoxDecoration(
                    color: themeColors.card,
                    borderRadius: AppTokens.cardBorderRadiusLg,
                    border: Border.all(color: themeColors.border),
                    boxShadow: AppTokens.softShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: themeColors.accentOrnament,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.school_outlined,
                          size: 28,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      Text(
                        l10n.learnEmptyTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Text(
                        l10n.learnEmptyBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                )
              else
                _buildInteractiveGuide(
                  context: context,
                  guides: filtered,
                  localeCode: localeCode,
                  l10n: l10n,
                  themeColors: themeColors,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInteractiveGuide({
    required BuildContext context,
    required List<LearnGuide> guides,
    required String localeCode,
    required AppLocalizations l10n,
    required AppThemeColors themeColors,
  }) {
    final theme = Theme.of(context);
    final activeGuide = guides.firstWhere(
      (g) => g.id == _selectedGuideId,
      orElse: () => guides.first,
    );

    if (activeGuide.steps.isEmpty) {
      return AppEmptyView(
        title: l10n.learnEmptyTitle,
        subtitle: l10n.learnEmptyBody,
      );
    }

    final safeIndex = _stepIndex.clamp(0, activeGuide.steps.length - 1);
    final step = activeGuide.steps[safeIndex];
    final total = activeGuide.steps.length;
    final percent = (((safeIndex + 1) / total) * 100).round();
    final hasNext = safeIndex < total - 1;
    final nextStepTitle =
        hasNext ? activeGuide.steps[safeIndex + 1].titleForLocale(localeCode) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (guides.length > 1) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final guide in guides) ...[
                  ChoiceChip(
                    label: Text(guide.titleForLocale(localeCode)),
                    selected: guide.id == activeGuide.id,
                    onSelected: (_) => setState(() {
                      _selectedGuideId = guide.id;
                      _stepIndex = 0;
                    }),
                  ),
                  const SizedBox(width: AppTokens.spaceSm),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.learnStepProgress(safeIndex + 1, total),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              l10n.learnPercentCompleted(percent),
              style: theme.textTheme.bodySmall?.copyWith(
                color: themeColors.mutedText,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spaceSm),
        ClipRRect(
          borderRadius: AppTokens.pillBorderRadius,
          child: LinearProgressIndicator(
            value: (safeIndex + 1) / total,
            minHeight: 8,
            backgroundColor: themeColors.accentOrnament,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.emerald),
          ),
        ),
        const SizedBox(height: AppTokens.spaceLg),
        Container(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          decoration: BoxDecoration(
            color: themeColors.card,
            borderRadius: AppTokens.cardBorderRadiusLg,
            border: Border.all(color: themeColors.border),
            boxShadow: AppTokens.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${step.stepNumber}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              Text(
                step.titleForLocale(localeCode),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              if (step.subtitleForLocale(localeCode).isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  step.subtitleForLocale(localeCode),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
              if (step.arabicText.isNotEmpty ||
                  step.transliteration.isNotEmpty ||
                  step.meaningForLocale(localeCode).isNotEmpty) ...[
                const SizedBox(height: AppTokens.spaceMd),
                Container(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  decoration: BoxDecoration(
                    color: themeColors.iconWell,
                    borderRadius: AppTokens.cardBorderRadius,
                    border: Border.all(color: themeColors.border),
                  ),
                  child: Column(
                    children: [
                      if (step.arabicText.isNotEmpty)
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            step.arabicText,
                            textAlign: TextAlign.center,
                            style: AppTheme.arabicTextStyle(
                              fontSize: 22,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      if (step.transliteration.isNotEmpty) ...[
                        if (step.arabicText.isNotEmpty)
                          const SizedBox(height: AppTokens.spaceSm),
                        Text(
                          '"${step.transliteration}"',
                          textAlign: TextAlign.center,
                          style: AppTheme.serifItalicStyle(
                            fontSize: 18,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                      if (step.meaningForLocale(localeCode).isNotEmpty) ...[
                        const SizedBox(height: AppTokens.spaceXs),
                        Text(
                          step.meaningForLocale(localeCode),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: themeColors.mutedText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (step.instructionForLocale(localeCode).isNotEmpty) ...[
                const SizedBox(height: AppTokens.spaceMd),
                Text(
                  step.instructionForLocale(localeCode),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              if (step.tagsForLocale(localeCode).isNotEmpty) ...[
                const SizedBox(height: AppTokens.spaceMd),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppTokens.spaceSm,
                  runSpacing: AppTokens.spaceSm,
                  children: [
                    for (final tag in step.tagsForLocale(localeCode))
                      Chip(
                        label: Text(tag),
                        backgroundColor: themeColors.accentOrnament,
                        side: BorderSide.none,
                      ),
                  ],
                ),
              ],
              if (activeGuide.sourceForLocale(localeCode).isNotEmpty) ...[
                const SizedBox(height: AppTokens.spaceMd),
                Text(
                  activeGuide.sourceForLocale(localeCode),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppTokens.spaceLg),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              key: const Key('learn_previous_step_button'),
              onPressed: safeIndex > 0 ? () => _setStep(safeIndex - 1) : null,
              child: Text(l10n.learnPreviousStep),
            ),
            Row(
              children: [
                for (var i = 0; i < total; i++)
                  Container(
                    width: i == safeIndex ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == safeIndex
                          ? AppColors.emerald
                          : themeColors.border,
                      borderRadius: AppTokens.pillBorderRadius,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 48),
          ],
        ),
        const SizedBox(height: AppTokens.spaceMd),
        FilledButton.icon(
          key: const Key('learn_next_step_button'),
          onPressed: hasNext ? () => _setStep(safeIndex + 1) : () => _setStep(0),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.emerald,
            foregroundColor: Colors.black,
          ),
          icon: Icon(hasNext ? Icons.arrow_forward : Icons.replay),
          label: Text(
            hasNext
                ? '${l10n.learnNextStep}: $nextStepTitle'
                : l10n.learnFinishStep,
          ),
        ),
      ],
    );
  }
}
