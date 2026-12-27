import 'package:material_ui/material_ui.dart';

import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Placeholder home screen for Phase 1.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
      ),
      body: AppEmptyView(
        icon: Icons.access_time_outlined,
        title: l10n.navHome,
        subtitle: l10n.homePlaceholderSubtitle,
      ),
    );
  }
}
