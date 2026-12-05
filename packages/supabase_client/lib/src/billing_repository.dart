import 'package:domain_models/domain_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'failures.dart';

class SupabaseBillingRepository implements BillingRepository {
  SupabaseBillingRepository(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>> _invoke(
    String function,
    Map<String, dynamic> body,
  ) async =>
      (await _client.functions.invoke(function, body: body)).data
          as Map<String, dynamic>;

  Future<void> _manage(Map<String, dynamic> body) =>
      guard(() => _invoke('manage_subscription', body));

  @override
  Future<List<Plan>> plans() => guard(() async {
    final rows = await _client
        .from('plans')
        .select()
        .eq('active', true)
        .not('price_fils', 'is', null)
        .order('price_fils');
    return [for (final row in rows) Plan.fromJson(row)];
  });

  @override
  Future<Subscription?> currentSubscription() => guard(() async {
    final row = await _client
        .from('subscriptions')
        // Named columns: the saved-card reference is not readable by the app.
        .select(
          'id, plan_id, status, ends_at, visits_left, '
          'cancel_at_period_end, frozen_to',
        )
        .eq('user_id', _client.auth.currentUser!.id)
        .inFilter('status', ['active', 'frozen'])
        .gt('ends_at', DateTime.now().toUtc().toIso8601String())
        .maybeSingle();
    return row == null ? null : Subscription.fromJson(row);
  });

  @override
  Future<Checkout> startCheckout(String planCode) => guard(() async {
    final data = await _invoke('create_checkout', {'plan_code': planCode});
    return Checkout(
      paymentId: data['payment_id'] as String,
      amountFils: data['amount_fils'] as int,
      url: Uri.parse(data['checkout_url'] as String),
    );
  });

  @override
  Future<void> completeMockPayment(String paymentId, {required bool success}) =>
      _manage({
        'action': 'mock_pay',
        'payment_id': paymentId,
        'success': success,
      });

  @override
  Future<void> cancelRenewal() => _manage({'action': 'cancel'});

  @override
  Future<void> resumeRenewal() => _manage({'action': 'resume'});

  @override
  Future<void> freeze(int days) => _manage({'action': 'freeze', 'days': days});

  @override
  Future<List<Invoice>> invoices() => guard(() async {
    // Row level security also lets admins see all; keep to this member's own.
    final rows = await _client
        .from('invoices')
        .select('*, payments!inner(user_id)')
        .eq('payments.user_id', _client.auth.currentUser!.id)
        .order('number', ascending: false);
    return [for (final row in rows) Invoice.fromJson(row)];
  });
}
