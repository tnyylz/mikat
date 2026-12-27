import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/core/services/location/city_entry.dart';
import 'package:mikat/core/services/location/device_location_service.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Location selection screen showing approximate-location rationale before
/// requesting permission, plus offline GeoNames city search.
class CityPickerScreen extends ConsumerStatefulWidget {
  const CityPickerScreen({
    super.key,
    this.onLocationResolved,
  });

  final ValueChanged<UserLocation>? onLocationResolved;

  @override
  ConsumerState<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends ConsumerState<CityPickerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleUseGps() async {
    final resolved = await ref
        .read(locationControllerProvider.notifier)
        .useApproximateGpsLocation();
    if (!mounted || resolved == null) return;
    _completeSelection(resolved);
  }

  Future<void> _handleSelectCity(CityEntry city) async {
    final selected = await ref
        .read(locationControllerProvider.notifier)
        .selectManualCity(city);
    if (!mounted) return;
    _completeSelection(selected);
  }

  void _completeSelection(UserLocation location) {
    final callback = widget.onLocationResolved;
    if (callback != null) {
      callback(location);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(location);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final locationState = ref.watch(locationControllerProvider);
    final catalogAsync = ref.watch(cityCatalogProvider);

    final showDeniedNotice = locationState.lastPermissionStatus != null &&
        locationState.lastPermissionStatus != LocationPermissionStatus.granted;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.locationPickerTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spaceMd,
              AppTokens.spaceSm,
              AppTokens.spaceMd,
              AppTokens.spaceSm,
            ),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: AppTokens.cardBorderRadius,
                side: BorderSide(color: themeColors.accentOrnament),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.locationRationaleTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppTokens.spaceXs),
                    Text(
                      l10n.locationRationaleBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: themeColors.mutedText,
                      ),
                    ),
                    if (showDeniedNotice) ...[
                      const SizedBox(height: AppTokens.spaceSm),
                      Text(
                        l10n.locationPermissionDeniedNotice,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppTokens.spaceMd),
                    FilledButton.icon(
                      key: const Key('use_gps_location_button'),
                      onPressed: locationState.isBusy ? null : _handleUseGps,
                      icon: const Icon(Icons.my_location_outlined),
                      label: Text(l10n.locationUseGpsButton),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spaceMd,
              vertical: AppTokens.spaceSm,
            ),
            child: TextField(
              key: const Key('city_search_field'),
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.locationSearchHint,
                filled: true,
                fillColor: themeColors.card,
                border: const OutlineInputBorder(
                  borderRadius: AppTokens.cardBorderRadius,
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: catalogAsync.when(
              loading: () => const AppLoadingView(),
              error: (error, _) => AppErrorView(
                details: error.toString(),
                onRetry: () => ref.invalidate(cityCatalogProvider),
              ),
              data: (catalog) {
                final results = catalog.searchCities(_query, limit: 40);
                if (results.isEmpty) {
                  return AppEmptyView(
                    icon: Icons.location_off_outlined,
                    title: l10n.locationNoResults,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceMd,
                    vertical: AppTokens.spaceXs,
                  ),
                  itemCount: results.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTokens.spaceXs),
                  itemBuilder: (context, index) {
                    final city = results[index];
                    return Card(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppTokens.minTouchTarget,
                        ),
                        child: ListTile(
                          leading: Icon(
                            Icons.location_city_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          title: Text(city.name),
                          subtitle: Text(
                            '${city.country} · ${city.timeZoneId}',
                            style: TextStyle(color: themeColors.mutedText),
                          ),
                          onTap: () => _handleSelectCity(city),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppTokens.spaceSm),
            child: Text(
              l10n.locationGeoNamesAttribution,
              style: theme.textTheme.bodySmall?.copyWith(
                color: themeColors.mutedText,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
