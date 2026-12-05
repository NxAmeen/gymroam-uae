import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'failures.dart';

Future<Map<String, dynamic>> _invoke(
  SupabaseClient client,
  String function,
  Map<String, dynamic> body,
) => guard(
  () async =>
      (await client.functions.invoke(function, body: body)).data
          as Map<String, dynamic>,
);

class SupabaseCheckinRepository implements CheckinRepository {
  SupabaseCheckinRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<QrPass> issuePass({
    required String deviceId,
    required String platform,
    double? lat,
    double? lng,
  }) async {
    final data = await _invoke(_client, 'issue_checkin_token', {
      'device_id': deviceId,
      'platform': platform,
      'lat': lat,
      'lng': lng,
    });
    return QrPass(
      token: data['token'] as String,
      expiresAt: DateTime.parse(data['expires_at'] as String),
    );
  }

  @override
  Future<void> useThisDevice({
    required String deviceId,
    required String platform,
  }) => _invoke(_client, 'issue_checkin_token', {
    'action': 'bind_device',
    'device_id': deviceId,
    'platform': platform,
  });

  @override
  Future<void> registerPushToken({
    required String deviceId,
    required String token,
  }) => _invoke(_client, 'issue_checkin_token', {
    'action': 'register_push',
    'device_id': deviceId,
    'platform': '',
    'push_token': token,
  });

  @override
  Future<List<ManualRequest>> manualRequests() => guard(() async {
    final rows = await _client
        .from('manual_requests')
        .select('id, gyms(name_en, name_ar)')
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('status', 'waiting');
    return [
      for (final row in rows)
        ManualRequest(
          id: row['id'] as String,
          gymNameEn: (row['gyms'] as Map?)?['name_en'] as String? ?? '',
          gymNameAr: (row['gyms'] as Map?)?['name_ar'] as String? ?? '',
        ),
    ];
  });

  @override
  Future<void> answerManualRequest(String id, {required bool accept}) async {
    final data = await _invoke(_client, 'issue_checkin_token', {
      'action': 'respond_manual',
      'request_id': id,
      'accept': accept,
    });
    // A refusal by the rules is an answer, not an HTTP error.
    if (accept && data['result'] != 'accepted') {
      throw AppFailure(FailureKind.validation, '${data['reason']}');
    }
  }

  @override
  Future<List<Visit>> history() => guard(() async {
    final rows = await _client
        .from('checkins')
        .select('id, status, reason, created_at, gyms(name_en, name_ar)')
        .eq('user_id', _client.auth.currentUser!.id)
        .inFilter('status', ['accepted', 'rejected', 'reversed'])
        .order('created_at', ascending: false)
        .limit(100);
    return [for (final row in rows) Visit.fromJson(row)];
  });
}

class SupabaseReceptionRepository implements ReceptionRepository {
  SupabaseReceptionRepository(this._client);

  final SupabaseClient _client;

  Future<DeskResult> _desk(Map<String, dynamic> body) async =>
      DeskResult.fromJson(await _invoke(_client, 'redeem_checkin', body));

  @override
  Future<List<StaffGym>> myGyms() => guard(() async {
    final rows = await _client
        .from('gym_staff')
        .select('gyms(id, name_en, name_ar)')
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('active', true);
    return [
      for (final row in rows)
        if (row['gyms'] case final Map<String, dynamic> gym)
          StaffGym(
            id: gym['id'] as String,
            nameEn: gym['name_en'] as String,
            nameAr: gym['name_ar'] as String,
          ),
    ];
  });

  @override
  Future<DeskResult> scan(String gymId, String token) =>
      _desk({'step': 'validate', 'gym_id': gymId, 'token': token});

  @override
  Future<DeskResult> confirm(
    String checkinId, {
    required String idempotencyKey,
    required bool override,
  }) => _desk({
    'step': 'confirm',
    'checkin_id': checkinId,
    'idempotency_key': idempotencyKey,
    'override': override,
  });

  @override
  Future<void> decline(String checkinId) =>
      _desk({'step': 'decline', 'checkin_id': checkinId});

  @override
  Future<List<Visit>> todaysVisits(String gymId) => guard(() async {
    // Midnight in Dubai, which is UTC+4 all year.
    final dubai = dubaiDate(DateTime.now().toUtc());
    final since = DateTime.utc(
      dubai.year,
      dubai.month,
      dubai.day,
    ).subtract(const Duration(hours: 4));
    final rows = await _client
        .from('checkins')
        .select('id, status, reason, created_at')
        .eq('gym_id', gymId)
        .gte('created_at', since.toIso8601String())
        .order('created_at', ascending: false);
    return [for (final row in rows) Visit.fromJson(row)];
  });

  @override
  Future<void> fileManualRequest(String gymId, String phone) => _invoke(
    _client,
    'redeem_checkin',
    {'step': 'manual', 'gym_id': gymId, 'phone': phone},
  );

  @override
  Future<void> reportIssue(String gymId, String text) => guard(
    () => _client.from('tickets').insert({
      'user_id': _client.auth.currentUser!.id,
      'gym_id': gymId,
      'kind': 'gym_issue',
      'body': text,
    }),
  );
}
