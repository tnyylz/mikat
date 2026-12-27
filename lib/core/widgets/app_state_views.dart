import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Standardized loading state view shared across screens.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({
    super.key,
    this.message,
  });

  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeColors = Theme.of(context).extension<AppThemeColors>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppTokens.spaceMd),
            Text(
              message ?? l10n.stateLoading,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: themeColors.mutedText,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standardized error state view with an optional retry action.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    this.title,
    this.details,
    this.onRetry,
  });

  final String? title;
  final String? details;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 40,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                Text(
                  title ?? l10n.stateErrorTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                if (details != null) ...[
                  const SizedBox(height: AppTokens.spaceSm),
                  Text(
                    details!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: themeColors.mutedText,
                    ),
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: AppTokens.spaceMd),
                  FilledButton(
                    onPressed: onRetry,
                    child: Text(l10n.stateRetry),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Standardized empty state view shared across screens.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    this.icon = Icons.inbox_outlined,
    this.title,
    this.subtitle,
  });

  final IconData icon;
  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: AppTokens.cardBorderRadius,
            side: BorderSide(color: themeColors.accentOrnament),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                Text(
                  title ?? l10n.stateEmptyTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AppTokens.spaceSm),
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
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
  }
}

/// Standardized permission-required state view with an optional request action.
class AppPermissionRequiredView extends StatelessWidget {
  const AppPermissionRequiredView({
    super.key,
    this.title,
    required this.description,
    this.onRequestPermission,
  });

  final String? title;
  final String description;
  final VoidCallback? onRequestPermission;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                Text(
                  title ?? l10n.statePermissionRequiredTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppTokens.spaceSm),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: themeColors.mutedText,
                  ),
                ),
                if (onRequestPermission != null) ...[
                  const SizedBox(height: AppTokens.spaceMd),
                  FilledButton(
                    onPressed: onRequestPermission,
                    child: Text(l10n.stateGrantPermission),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
