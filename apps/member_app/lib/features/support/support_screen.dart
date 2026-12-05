import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import '../billing/billing_text.dart';
import 'providers.dart';
import 'ticket_form.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.support)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const TicketForm())),
        icon: const Icon(Icons.edit_outlined),
        label: Text(l.newTicket),
      ),
      body: ResponsiveBody(
        child: ref
            .watch(ticketsProvider)
            .when(
              loading: () => const StateView.loading(),
              error: (error, _) => StateView.error(
                error,
                onRetry: () => ref.invalidate(ticketsProvider),
              ),
              data: (tickets) => tickets.isEmpty
                  ? StateView.empty(message: l.noTickets)
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 88),
                      children: [
                        for (final ticket in tickets)
                          ListTile(
                            title: Text(ticket.body),
                            subtitle: Text(
                              [
                                switch (ticket.status) {
                                  'open' => l.ticketOpen,
                                  'closed' => l.ticketClosed,
                                  _ => l.ticketInProgress,
                                },
                                dateText(context, ticket.createdAt),
                              ].join(' · '),
                            ),
                          ),
                      ],
                    ),
            ),
      ),
    );
  }
}
