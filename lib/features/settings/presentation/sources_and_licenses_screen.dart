import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Displays data attributions, open-source licenses, and contact information.
class SourcesAndLicensesScreen extends StatelessWidget {
  const SourcesAndLicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final attributions = <({String title, String body})>[
      (
        title: l10n.sourcesGeoNamesTitle,
        body: l10n.sourcesGeoNamesBody,
      ),
      (
        title: l10n.sourcesPrayerCalcTitle,
        body: l10n.sourcesPrayerCalcBody,
      ),
      (
        title: l10n.sourcesQuranNoticeTitle,
        body: l10n.sourcesQuranNoticeBody,
      ),
      (
        title: l10n.sourcesLearnTitle,
        body: l10n.sourcesLearnBody,
      ),
      (
        title: l10n.sourcesTravelTitle,
        body: l10n.sourcesTravelBody,
      ),
      (
        title: l10n.sourcesContactTitle,
        body: l10n.sourcesContactBody,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sourcesLicensesTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        children: [
          for (var i = 0; i < attributions.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTokens.spaceSm),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attributions[i].title,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppTokens.spaceXs),
                    Text(
                      attributions[i].body,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppTokens.spaceMd),
          FilledButton.icon(
            key: const Key('sources_open_licenses_button'),
            onPressed: () {
              showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
              );
            },
            icon: const Icon(Icons.description_outlined),
            label: Text(l10n.sourcesViewOpenSourceLicenses),
          ),
        ],
      ),
    );
  }
}
