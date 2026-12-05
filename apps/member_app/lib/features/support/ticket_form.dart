import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';

/// A support message, or a refused-entry report when a gym is given.
class TicketForm extends ConsumerStatefulWidget {
  const TicketForm({super.key, this.gymId});

  final String? gymId;

  @override
  ConsumerState<TicketForm> createState() => _TicketFormState();
}

class _TicketFormState extends ConsumerState<TicketForm> {
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(supportRepositoryProvider)
          .submit(text, gymId: widget.gymId);
      ref.invalidate(ticketsProvider);
      messenger.showSnackBar(SnackBar(content: Text(l.reportSent)));
      navigator.pop();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, error))));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.gymId == null ? l.newTicket : l.reportRefused),
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              key: const Key('ticketText'),
              controller: _text,
              minLines: 4,
              maxLines: 8,
              maxLength: 4000,
              decoration: InputDecoration(labelText: l.describeProblem),
            ),
            FilledButton(onPressed: _busy ? null : _send, child: Text(l.send)),
          ],
        ),
      ),
    );
  }
}
