import 'package:core/core.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'failure_text.dart';

/// The loading, empty, error and offline states shared by every screen.
class StateView extends StatelessWidget {
  const StateView._({this.icon, this.title, this.body, this.onRetry});

  const StateView.loading() : this._();

  const StateView.empty({required String message, IconData? icon})
    : this._(icon: icon ?? Icons.inbox_outlined, body: message);

  /// An error with a network cause is shown as the offline state.
  static Widget error(Object error, {required VoidCallback onRetry}) => Builder(
    builder: (context) {
      final l = AppLocalizations.of(context);
      final offline = error is AppFailure && error.kind == FailureKind.network;
      return StateView._(
        icon: offline ? Icons.wifi_off : Icons.error_outline,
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
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Icon(icon, size: 56),
            if (title != null) Text(title!, style: text.headlineSmall),
            Text(body!, style: text.bodyLarge, textAlign: TextAlign.center),
            if (onRetry != null)
              FilledButton(onPressed: onRetry, child: Text(l.retry)),
          ],
        ),
      ),
    );
  }
}
