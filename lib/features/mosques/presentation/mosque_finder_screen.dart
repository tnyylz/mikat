import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/location/presentation/city_picker_screen.dart';
import 'package:mikat/features/mosques/data/mosque_launcher_service.dart';
import 'package:mikat/features/mosques/domain/mosque_search_uri_builder.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Opens the device's maps app to search for mosques near the active city/GPS
/// coordinates without requiring any in-app maps SDK or API key.
class MosqueFinderScreen extends ConsumerStatefulWidget {
  const MosqueFinderScreen({super.key});

  @override
  ConsumerState<MosqueFinderScreen> createState() => _MosqueFinderScreenState();
}

class _MosqueFinderScreenState extends ConsumerState<MosqueFinderScreen> {
  MosqueSearchPreset _preset = MosqueSearchPreset.mosque;
  bool _launching = false;

  String _presetLabel(MosqueSearchPreset preset, AppLocalizations l10n) {
    switch (preset) {
      case MosqueSearchPreset.mosque:
        return l10n.mosquesPresetMosque;
      case MosqueSearchPreset.masjid:
        return l10n.mosquesPresetMasjid;
      case MosqueSearchPreset.fridayMosque:
        return l10n.mosquesPresetFriday;
    }
  }

  Future<void> _openMaps() async {
    if (_launching) return;
    setState(() => _launching = true);
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final location = ref.read(locationControllerProvider).activeLocation;
    try {
      final launched =
          await ref.read(mosqueMapLauncherProvider).openNearbyMosques(
                location: location,
                query: _preset.queryForLocale(localeCode),
              );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.mosquesLaunchError)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _launching = false);
      }
    }
  }

  void _openCityPicker() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CityPickerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final location = ref.watch(locationControllerProvider).activeLocation;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mosquesTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        children: [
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
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: themeColors.accentOrnament,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mosque_outlined,
                      size: 32,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Text(
                  l10n.mosquesTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                Text(
                  l10n.mosquesSubtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
                const SizedBox(height: AppTokens.spaceLg),
                Container(
                  padding: const EdgeInsets.all(AppTokens.spaceMd),
                  decoration: BoxDecoration(
                    color: themeColors.iconWell,
                    borderRadius: AppTokens.cardBorderRadius,
                    border: Border.all(color: themeColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: AppTokens.spaceSm),
                      Expanded(
                        child: Text(
                          location != null
                              ? l10n.mosquesCoordinatesLabel(
                                  location.cityName,
                                  location.latitude.toStringAsFixed(3),
                                  location.longitude.toStringAsFixed(3),
                                )
                              : l10n.mosquesNoLocationTitle,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      TextButton(
                        key: const Key('mosques_pick_city_button'),
                        onPressed: _openCityPicker,
                        child: Text(l10n.homeSelectLocationAction),
                      ),
                    ],
                  ),
                ),
                if (location == null) ...[
                  const SizedBox(height: AppTokens.spaceSm),
                  Text(
                    l10n.mosquesNoLocationSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: themeColors.mutedText,
                    ),
                  ),
                ],
                const SizedBox(height: AppTokens.spaceLg),
                Wrap(
                  spacing: AppTokens.spaceSm,
                  runSpacing: AppTokens.spaceSm,
                  children: [
                    for (final preset in MosqueSearchPreset.values)
                      ChoiceChip(
                        key: Key('mosques_preset_${preset.name}'),
                        label: Text(_presetLabel(preset, l10n)),
                        selected: _preset == preset,
                        onSelected: (_) => setState(() => _preset = preset),
                      ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceLg),
                FilledButton.icon(
                  key: const Key('mosques_open_maps_button'),
                  onPressed: _launching ? null : _openMaps,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.near_me_outlined),
                  label: Text(l10n.mosquesOpenMapsButton),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
