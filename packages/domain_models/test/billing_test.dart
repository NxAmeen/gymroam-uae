import 'package:domain_models/domain_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads subscription and invoice rows', () {
    final sub = Subscription.fromJson({
      'id': 's',
      'plan_id': 'p',
      'status': 'frozen',
      'ends_at': '2027-01-01T10:00:00+00:00',
      'visits_left': 3,
      'frozen_to': null,
    });
    expect(sub.status, SubscriptionStatus.frozen);
    expect(sub.endsAt, DateTime.utc(2027, 1, 1, 10));

    final invoice = Invoice.fromJson({
      'id': 'i',
      'number': 7,
      'net_fils': 28476,
      'vat_fils': 1424,
      'total_fils': 29900,
      'buyer_name': 'A',
      'description': 'Roam 8',
      'created_at': '2026-12-05T00:00:00Z',
      'seller': {'name': 'DRAFT'},
      'trn': null,
    });
    expect(invoice.netFils + invoice.vatFils, invoice.totalFils);
  });
}
