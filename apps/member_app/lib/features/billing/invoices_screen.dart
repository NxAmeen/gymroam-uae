import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'billing_text.dart';
import 'invoice_pdf.dart';
import 'providers.dart';

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.invoices)),
      body: ResponsiveBody(
        child: ref
            .watch(invoicesProvider)
            .when(
              loading: () => const StateView.loading(),
              error: (error, _) => StateView.error(
                error,
                onRetry: () => ref.invalidate(invoicesProvider),
              ),
              data: (invoices) => invoices.isEmpty
                  ? StateView.empty(
                      message: l.noInvoices,
                      icon: Icons.receipt_long,
                    )
                  : ListView(
                      children: [
                        for (final invoice in invoices)
                          ListTile(
                            title: Text(
                              '${invoiceNumber(invoice)} · '
                              '${invoice.description}',
                            ),
                            subtitle: Text(
                              '${dateText(context, invoice.createdAt)} · '
                              '${formatAed(invoice.totalFils, l.localeName)}',
                            ),
                            trailing: IconButton(
                              tooltip: l.shareInvoice,
                              icon: const Icon(Icons.share),
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                try {
                                  await ref.read(shareInvoiceProvider)(invoice);
                                } catch (error) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(failureText(l, error)),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                      ],
                    ),
            ),
      ),
    );
  }
}
