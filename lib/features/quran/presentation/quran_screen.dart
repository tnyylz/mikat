import 'package:material_ui/material_ui.dart';

import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Placeholder Quran screen for Phase 1.
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navQuran),
      ),
      body: AppEmptyView(
        icon: Icons.menu_book_outlined,
        title: l10n.navQuran,
        subtitle: l10n.quranPlaceholderSubtitle,
      ),
    );
  }
}
