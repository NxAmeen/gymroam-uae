import 'package:domain_models/domain_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'failures.dart';

class SupabaseSupportRepository implements SupportRepository {
  SupabaseSupportRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Ticket>> tickets() => guard(() async {
    final rows = await _client
        .from('tickets')
        .select('kind, body, status, created_at')
        .eq('user_id', _client.auth.currentUser!.id)
        .order('created_at', ascending: false);
    return [for (final row in rows) Ticket.fromJson(row)];
  });

  @override
  Future<void> submit(String text, {String? gymId}) => guard(
    () => _client.from('tickets').insert({
      'user_id': _client.auth.currentUser!.id,
      'gym_id': gymId,
      'kind': gymId == null ? 'support' : 'refused_entry',
      'body': text,
    }),
  );

  @override
  Future<void> deleteAccount() => guard(
    () => _client.functions.invoke('delete_account', body: {'confirm': true}),
  );
}

class SupabasePortalRepository implements PortalRepository {
  SupabasePortalRepository(this._client);

  final SupabaseClient _client;

  Future<List<DbRow>> _rows(Future<dynamic> Function() run) => guard(
    () async => [
      for (final row in await run() as List) row as Map<String, dynamic>,
    ],
  );

  Future<void> _do(Future<dynamic> Function() run) =>
      guard(() async => await run());

  @override
  Future<List<DbRow>> list(PortalList list, {String? search}) => _rows(
    () => switch (list) {
      PortalList.members => _client.rpc(
        'admin_members',
        params: {'p_query': search},
      ),
      PortalList.payments => _client.rpc('admin_payments'),
      PortalList.payouts =>
        _client
            .from('payouts')
            .select('*, gyms(name_en, name_ar)')
            .order('period', ascending: false)
            .limit(200),
      PortalList.plans => _client.from('plans').select().order('price_fils'),
      PortalList.fraudFlags =>
        _client
            .from('fraud_flags')
            .select('*, gyms(name_en, name_ar)')
            .isFilter('resolved_at', null)
            .order('created_at', ascending: false)
            .limit(200),
      PortalList.tickets =>
        _client
            .from('tickets')
            .select('*, gyms(name_en, name_ar)')
            .neq('status', 'closed')
            .order('created_at')
            .limit(200),
      PortalList.auditLog =>
        _client
            .from('audit_log')
            .select('action, entity, entity_id, actor_id, created_at')
            .order('created_at', ascending: false)
            .limit(200),
    },
  );

  @override
  Future<void> runPayouts(String month) =>
      _do(() => _client.rpc('run_payouts', params: {'p_period': month}));

  @override
  Future<void> setPayoutStatus(String id, String status) => _do(
    () => _client.rpc(
      'set_payout_status',
      params: {'p_payout': id, 'p_status': status},
    ),
  );

  @override
  Future<void> refund(String paymentId, int amountFils) => _do(
    () => _client.functions.invoke(
      'manage_subscription',
      body: {
        'action': 'refund',
        'payment_id': paymentId,
        'amount_fils': amountFils,
      },
    ),
  );

  @override
  Future<void> resetDevice(String userId) =>
      _do(() => _client.rpc('admin_reset_device', params: {'p_user': userId}));

  @override
  Future<void> correctIdentity(String userId, String gender, String dob) => _do(
    () => _client.rpc(
      'admin_correct_identity',
      params: {'p_user': userId, 'p_gender': gender, 'p_dob': dob},
    ),
  );

  @override
  Future<void> savePlan(String id, {required int? priceFils, int? visits}) =>
      _do(
        () => _client
            .from('plans')
            .update({'price_fils': priceFils, 'visits': visits})
            .eq('id', id),
      );

  @override
  Future<void> setPlanActive(String id, bool active) =>
      _do(() => _client.from('plans').update({'active': active}).eq('id', id));

  @override
  Future<void> resolveFlag(String id) => _do(
    () => _client
        .from('fraud_flags')
        .update({'resolved_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id),
  );

  @override
  Future<void> setTicketStatus(String id, String status) => _do(
    () => _client.from('tickets').update({'status': status}).eq('id', id),
  );

  @override
  Future<List<DbRow>> myGyms() => guard(() async {
    final rows = await _client
        .from('gym_staff')
        .select('gyms(id, name_en, name_ar)')
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('role', 'manager')
        .eq('active', true);
    return [
      for (final row in rows)
        if (row['gyms'] case final Map<String, dynamic> gym) gym,
    ];
  });

  @override
  Future<DbRow> gymSummary(String gymId) => guard(
    () async =>
        await _client.rpc('gym_summary', params: {'p_gym': gymId})
            as Map<String, dynamic>,
  );

  @override
  Future<void> saveGymProfile(
    String gymId, {
    required String nameEn,
    required String nameAr,
  }) => _do(
    () => _client
        .from('gyms')
        .update({'name_en': nameEn, 'name_ar': nameAr})
        .eq('id', gymId),
  );

  @override
  Future<List<DbRow>> gymHours(String gymId) => _rows(
    () =>
        _client.from('gym_hours').select().eq('gym_id', gymId).order('weekday'),
  );

  @override
  Future<void> setDailyHours(String gymId, String opens, String closes) =>
      _do(() async {
        await _client.from('gym_hours').delete().eq('gym_id', gymId);
        await _client.from('gym_hours').insert([
          for (var day = 1; day <= 7; day++)
            {'gym_id': gymId, 'weekday': day, 'opens': opens, 'closes': closes},
        ]);
      });

  @override
  Future<List<DbRow>> gymRules(String gymId) =>
      _rows(() => _client.from('gym_rules').select().eq('gym_id', gymId));

  @override
  Future<void> addRule(String gymId, DbRow rule) =>
      _do(() => _client.from('gym_rules').insert({...rule, 'gym_id': gymId}));

  @override
  Future<void> removeRule(String id) =>
      _do(() => _client.from('gym_rules').delete().eq('id', id));

  @override
  Future<List<DbRow>> staff(String gymId) =>
      _rows(() => _client.rpc('gym_staff_list', params: {'p_gym': gymId}));

  @override
  Future<void> addStaff(String gymId, String phone) => _do(
    () => _client.rpc(
      'add_gym_staff',
      params: {'p_gym': gymId, 'p_phone': phone},
    ),
  );

  @override
  Future<void> setStaffActive(String id, bool active) => _do(
    () => _client.from('gym_staff').update({'active': active}).eq('id', id),
  );

  @override
  Future<List<DbRow>> visits(String gymId, String from, String to) => _rows(
    () => _client.rpc(
      'gym_visits',
      params: {'p_gym': gymId, 'p_from': from, 'p_to': to},
    ),
  );

  @override
  Future<List<DbRow>> gymPayouts(String gymId) => _rows(
    () => _client
        .from('payouts')
        .select()
        .eq('gym_id', gymId)
        .order('period', ascending: false),
  );

  @override
  Future<List<DbRow>> statement(String payoutId) => _rows(
    () => _client.rpc('payout_statement', params: {'p_payout': payoutId}),
  );
}
