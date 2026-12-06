import 'package:core/core.dart';
import 'package:localization/localization.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'failure_text.dart';
import 'widgets.dart';

/// The loading, empty, error and offline states shared by every screen.
class StateView extends StatelessWidget {
  const StateView._({this.icon, this.title, this.body, this.onRetry});

  const StateView.loading() : this._();

  const StateView.empty({required String message, IconData? icon})
    : this._(icon: icon ?? LucideIcons.inbox, body: message);

  /// An error with a network cause is shown as the offline state.
  static Widget error(Object error, {required VoidCallback onRetry}) => Builder(
    builder: (context) {
      final l = AppLocalizations.of(context);
      final offline = error is AppFailure && error.kind == FailureKind.network;
      return StateView._(
        icon: offline ? LucideIcons.wifiOff : LucideIcons.triangleAlert,
        title: offline ? l.offlineTitle : l.errorTitle,
        body: offline ? l.offlineBody : failureText(l, error),
        onRetry: onRetry,
      );
    },
  );

  final IconData? icon;
  final String? title;
  final String? body;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (icon == null) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l.loading),
      );
    }
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Reveal(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: Gap.md,
              children: [
                IconBadge(icon!, size: 88),
                if (title != null)
                  Text(
                    title!,
                    style: text.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                Text(
                  body!,
                  style: text.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (onRetry != null)
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(LucideIcons.refreshCw, size: 18),
                    label: Text(l.retry),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
