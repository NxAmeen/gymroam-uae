import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';
import 'package:pdf/widgets.dart' as pw;

String invoiceNumber(Invoice invoice) =>
    'INV-${invoice.number.toString().padLeft(6, '0')}';

/// Without a tax registration number it is not presented as a tax invoice.
String invoiceTitle(Invoice invoice) =>
    invoice.trn == null ? 'Invoice (draft)' : 'Tax Invoice';

Future<Uint8List> buildInvoicePdf(
  Invoice invoice, {
  List<pw.Font> fallback = const [],
}) {
  final document = pw.Document(
    theme: pw.ThemeData.withFont(fontFallback: fallback),
  );
  final date = dubaiDate(invoice.createdAt).toIso8601String().substring(0, 10);
  final address = invoice.seller['address'] as String?;

  pw.Widget line(String label, String value) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [pw.Text(label), _text(value)],
  );

  document.addPage(
    pw.Page(
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(
            invoiceTitle(invoice),
            style: const pw.TextStyle(fontSize: 22),
          ),
          pw.SizedBox(height: 16),
          _text('${invoice.seller['name'] ?? ''}'),
          if (address != null) _text(address),
          if (invoice.trn != null) pw.Text('TRN: ${invoice.trn}'),
          pw.SizedBox(height: 16),
          line('Invoice number', invoiceNumber(invoice)),
          line('Date', date),
          line('Billed to', invoice.buyerName),
          pw.Divider(),
          line(invoice.description, formatAed(invoice.netFils, 'en')),
          line('VAT 5%', formatAed(invoice.vatFils, 'en')),
          pw.Divider(),
          line('Total', formatAed(invoice.totalFils, 'en')),
        ],
      ),
    ),
  );
  return document.save();
}

pw.Widget _text(String value) => pw.Text(
  value,
  textDirection: RegExp(r'[؀-ۿ]').hasMatch(value)
      ? pw.TextDirection.rtl
      : pw.TextDirection.ltr,
);
