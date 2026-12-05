// Hand-written rather than generated: Windows Application Control blocked the
// code generator when these were added. Convert to freezed when it runs again.

enum SubscriptionStatus { pending, active, frozen, expired, cancelled }

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

class Plan {
  const Plan({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameAr,
    required this.priceFils,
    required this.visits,
    required this.durationDays,
    this.autoRenew = false,
    this.freezeAllowed = false,
  });

  factory Plan.fromJson(Map<String, dynamic> json) => Plan(
    id: json['id'] as String,
    code: json['code'] as String,
    nameEn: json['name_en'] as String,
    nameAr: json['name_ar'] as String,
    priceFils: json['price_fils'] as int,
    visits: json['visits'] as int,
    durationDays: json['duration_days'] as int,
    autoRenew: json['auto_renew'] as bool? ?? false,
    freezeAllowed: json['freeze_allowed'] as bool? ?? false,
  );

  final String id;
  final String code;
  final String nameEn;
  final String nameAr;
  final int priceFils;
  final int visits;
  final int durationDays;
  final bool autoRenew;
  final bool freezeAllowed;
}

class Subscription {
  const Subscription({
    required this.id,
    required this.planId,
    required this.status,
    required this.endsAt,
    required this.visitsLeft,
    this.cancelAtPeriodEnd = false,
    this.frozenTo,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
    id: json['id'] as String,
    planId: json['plan_id'] as String,
    status: SubscriptionStatus.values.byName(json['status'] as String),
    endsAt: _date(json['ends_at'])!,
    visitsLeft: json['visits_left'] as int,
    cancelAtPeriodEnd: json['cancel_at_period_end'] as bool? ?? false,
    frozenTo: _date(json['frozen_to']),
  );

  final String id;
  final String planId;
  final SubscriptionStatus status;
  final DateTime endsAt;
  final int visitsLeft;
  final bool cancelAtPeriodEnd;
  final DateTime? frozenTo;
}

/// A snapshot taken when the invoice was issued.
class Invoice {
  const Invoice({
    required this.id,
    required this.number,
    required this.netFils,
    required this.vatFils,
    required this.totalFils,
    required this.buyerName,
    required this.description,
    required this.createdAt,
    this.seller = const {},
    this.trn,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
    id: json['id'] as String,
    number: json['number'] as int,
    netFils: json['net_fils'] as int,
    vatFils: json['vat_fils'] as int,
    totalFils: json['total_fils'] as int,
    buyerName: json['buyer_name'] as String,
    description: json['description'] as String,
    createdAt: _date(json['created_at'])!,
    seller: json['seller'] as Map<String, dynamic>? ?? const {},
    trn: json['trn'] as String?,
  );

  final String id;
  final int number;
  final int netFils;
  final int vatFils;
  final int totalFils;
  final String buyerName;
  final String description;
  final DateTime createdAt;
  final Map<String, dynamic> seller;
  final String? trn;
}

class Checkout {
  const Checkout({
    required this.paymentId,
    required this.amountFils,
    required this.url,
  });

  final String paymentId;
  final int amountFils;
  final Uri url;

  /// The development gateway has no payment page.
  bool get isMock => url.scheme == 'mock';
}

/// All methods throw AppFailure. Prices and activation come from the server.
abstract interface class BillingRepository {
  Future<List<Plan>> plans();
  Future<Subscription?> currentSubscription();
  Future<Checkout> startCheckout(String planCode);
  Future<void> completeMockPayment(String paymentId, {required bool success});
  Future<void> cancelRenewal();
  Future<void> resumeRenewal();
  Future<void> freeze(int days);
  Future<List<Invoice>> invoices();
}
