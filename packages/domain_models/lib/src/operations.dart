/// A database row shown in a portal list.
typedef DbRow = Map<String, dynamic>;

enum PortalList {
  members,
  payments,
  payouts,
  plans,
  fraudFlags,
  tickets,
  auditLog,
}

/// Admin and gym manager side. The server decides who may do what.
/// All methods throw AppFailure.
abstract interface class PortalRepository {
  Future<List<DbRow>> list(PortalList list, {String? search});

  Future<void> runPayouts(String month);
  Future<void> setPayoutStatus(String id, String status);
  Future<void> refund(String paymentId, int amountFils);
  Future<void> resetDevice(String userId);
  Future<void> correctIdentity(String userId, String gender, String dob);
  Future<void> savePlan(String id, {required int? priceFils, int? visits});
  Future<void> setPlanActive(String id, bool active);
  Future<void> resolveFlag(String id);
  Future<void> setTicketStatus(String id, String status);

  Future<List<DbRow>> myGyms();
  Future<DbRow> gymSummary(String gymId);
  Future<void> saveGymProfile(
    String gymId, {
    required String nameEn,
    required String nameAr,
  });
  Future<List<DbRow>> gymHours(String gymId);
  Future<void> setDailyHours(String gymId, String opens, String closes);
  Future<List<DbRow>> gymRules(String gymId);
  Future<void> addRule(String gymId, DbRow rule);
  Future<void> removeRule(String id);
  Future<List<DbRow>> staff(String gymId);
  Future<void> addStaff(String gymId, String phone);
  Future<void> setStaffActive(String id, bool active);
  Future<List<DbRow>> visits(String gymId, String from, String to);
  Future<List<DbRow>> gymPayouts(String gymId);
  Future<List<DbRow>> statement(String payoutId);
}

class Ticket {
  const Ticket({
    required this.kind,
    required this.body,
    required this.status,
    required this.createdAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    kind: json['kind'] as String,
    body: json['body'] as String,
    status: json['status'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  final String kind;
  final String body;
  final String status;
  final DateTime createdAt;
}

/// Member side. All methods throw AppFailure.
abstract interface class SupportRepository {
  Future<List<Ticket>> tickets();

  /// A gym id makes it a refused-entry report.
  Future<void> submit(String text, {String? gymId});

  /// Permanent. The caller signs out afterwards.
  Future<void> deleteAccount();
}
