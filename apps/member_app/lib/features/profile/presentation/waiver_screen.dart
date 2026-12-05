import 'package:auth_feature/auth_feature.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

class WaiverScreen extends ConsumerStatefulWidget {
  const WaiverScreen({super.key});

  @override
  ConsumerState<WaiverScreen> createState() => _WaiverState();
}

class _WaiverState extends ConsumerState<WaiverScreen> {
  bool _agreed = false;
  bool _busy = false;

  Future<void> _accept() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(profileRepositoryProvider).acceptConsents();
      ref.invalidate(sessionProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, error))));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.waiverTitle)),
      body: ResponsiveBody(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(l.waiverPlaceholder),
                  ),
                ),
                CheckboxListTile(
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  title: Text(l.acceptTerms),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                FilledButton(
                  key: const Key('acceptButton'),
                  onPressed: _agreed && !_busy ? _accept : null,
                  child: Text(l.accept),
                ),
                TextButton(
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                  child: Text(l.signOut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
