import 'package:auth_feature/auth_feature.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteState();
}

class _DeleteState extends ConsumerState<DeleteAccountScreen> {
  bool _understood = false;
  bool _busy = false;

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final auth = ref.read(authRepositoryProvider);
    setState(() => _busy = true);
    try {
      await ref.read(supportRepositoryProvider).deleteAccount();
    } catch (error) {
      final lastAdmin =
          error is AppFailure && (error.detail ?? '').contains('LAST_ADMIN');
      messenger.showSnackBar(
        SnackBar(
          content: Text(lastAdmin ? l.errorLastAdmin : failureText(l, error)),
        ),
      );
      if (mounted) setState(() => _busy = false);
      return;
    }
    try {
      await auth.signOut();
    } catch (_) {
      // The account is already closed; the server may refuse the sign-out.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.deleteAccount)),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l.deleteWarning),
            const SizedBox(height: 16),
            CheckboxListTile(
              value: _understood,
              onChanged: (v) => setState(() => _understood = v ?? false),
              title: Text(l.deletePermanently),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            FilledButton(
              key: const Key('deleteAccount'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: _understood && !_busy ? _delete : null,
              child: Text(l.deleteAccount),
            ),
          ],
        ),
      ),
    );
  }
}
