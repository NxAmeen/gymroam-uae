// Hand-written like billing.dart, while the code generator is blocked on Windows.

class QrPass {
  const QrPass({required this.token, required this.expiresAt});

  final String token;
  final DateTime expiresAt;
}

class Visit {
  const Visit({
    required this.id,
    required this.status,
    required this.createdAt,
    this.reason,
    this.gymNameEn = '',
    this.gymNameAr = '',
  });

  factory Visit.fromJson(Map<String, dynamic> json) {
    final gym = json['gyms'] as Map<String, dynamic>?;
    return Visit(
      id: json['id'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      reason: json['reason'] as String?,
      gymNameEn: gym?['name_en'] as String? ?? '',
      gymNameAr: gym?['name_ar'] as String? ?? '',
    );
  }

  final String id;
  final String status;
  final DateTime createdAt;
  final String? reason;
  final String gymNameEn;
  final String gymNameAr;
}

/// A visit staff filed for a member who had no data, awaiting their answer.
class ManualRequest {
  const ManualRequest({
    required this.id,
    required this.gymNameEn,
    required this.gymNameAr,
  });

  final String id;
  final String gymNameEn;
  final String gymNameAr;
}

class StaffGym {
  const StaffGym({
    required this.id,
    required this.nameEn,
    required this.nameAr,
  });

  final String id;
  final String nameEn;
  final String nameAr;
}

/// The server's answer at the desk: pending, accepted or rejected.
class DeskResult {
  const DeskResult({
    required this.result,
    this.reason,
    this.checkinId,
    this.name,
    this.photoUrl,
    this.needsOverride = false,
    this.visitsLeft,
  });

  factory DeskResult.fromJson(Map<String, dynamic> json) => DeskResult(
    result: json['result'] as String,
    reason: json['reason'] as String?,
    checkinId: json['checkin_id'] as String?,
    name: json['name'] as String?,
    photoUrl: json['photo_url'] as String?,
    needsOverride: json['needs_override'] as bool? ?? false,
    visitsLeft: json['visits_left'] as int?,
  );

  final String result;
  final String? reason;
  final String? checkinId;
  final String? name;
  final String? photoUrl;
  final bool needsOverride;
  final int? visitsLeft;

  bool get isPending => result == 'pending';
  bool get isAccepted => result == 'accepted';
}

/// Member side. All methods throw AppFailure.
abstract interface class CheckinRepository {
  Future<QrPass> issuePass({
    required String deviceId,
    required String platform,
    double? lat,
    double? lng,
  });
  Future<void> useThisDevice({
    required String deviceId,
    required String platform,
  });

  /// Tells the server where to send push messages for this phone.
  Future<void> registerPushToken({
    required String deviceId,
    required String token,
  });
  Future<List<ManualRequest>> manualRequests();
  Future<void> answerManualRequest(String id, {required bool accept});
  Future<List<Visit>> history();
}

/// Reception side. All methods throw AppFailure.
abstract interface class ReceptionRepository {
  Future<List<StaffGym>> myGyms();
  Future<DeskResult> scan(String gymId, String token);

  /// Retrying with the same key never deducts twice.
  Future<DeskResult> confirm(
    String checkinId, {
    required String idempotencyKey,
    required bool override,
  });
  Future<void> decline(String checkinId);
  Future<List<Visit>> todaysVisits(String gymId);
  Future<void> fileManualRequest(String gymId, String phone);
  Future<void> reportIssue(String gymId, String text);
}
