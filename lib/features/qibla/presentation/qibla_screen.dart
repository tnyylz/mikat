import 'package:material_ui/material_ui.dart';

import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Placeholder Qibla screen for Phase 1.
class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navQibla),
      ),
      body: AppEmptyView(
        icon: Icons.explore_outlined,
        title: l10n.navQibla,
        subtitle: l10n.qiblaPlaceholderSubtitle,
      ),
    );
  }
}
