import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// In-app summary of Mîkat's KVKK/GDPR-aligned privacy policy.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final sections = <({String title, String body})>[
      (
        title: l10n.privacySectionOfflineTitle,
        body: l10n.privacySectionOfflineBody,
      ),
      (
        title: l10n.privacySectionLocationTitle,
        body: l10n.privacySectionLocationBody,
      ),
      (
        title: l10n.privacySectionAdsTitle,
        body: l10n.privacySectionAdsBody,
      ),
      (
        title: l10n.privacySectionContactTitle,
        body: l10n.privacySectionContactBody,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyPolicyTitle),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        itemCount: sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppTokens.spaceSm),
        itemBuilder: (context, index) {
          final section = sections[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppTokens.spaceXs),
                  Text(
                    section.body,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
