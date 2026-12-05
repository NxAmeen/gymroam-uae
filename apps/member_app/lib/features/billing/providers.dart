import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import 'invoice_pdf.dart';

final billingRepositoryProvider = Provider<BillingRepository>(
  (ref) => throw UnimplementedError('billingRepositoryProvider'),
);

final plansProvider = FutureProvider<List<Plan>>(
  (ref) => ref.watch(billingRepositoryProvider).plans(),
);

final subscriptionProvider = FutureProvider<Subscription?>((ref) {
  // Reload when a different member signs in.
  ref.watch(userProvider);
  return ref.watch(billingRepositoryProvider).currentSubscription();
});

final invoicesProvider = FutureProvider.autoDispose<List<Invoice>>(
  (ref) => ref.watch(billingRepositoryProvider).invoices(),
);

final shareInvoiceProvider = Provider<Future<void> Function(Invoice)>(
  (ref) => (invoice) async {
    // Names may be in Arabic, which the built-in PDF fonts cannot draw.
    final arabic = await PdfGoogleFonts.notoSansArabicRegular();
    await Printing.sharePdf(
      bytes: await buildInvoicePdf(invoice, fallback: [arabic]),
      filename: '${invoiceNumber(invoice)}.pdf',
    );
  },
);
