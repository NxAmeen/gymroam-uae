import 'dart:async';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';

class FakeAuth implements AuthRepository {
  FakeAuth([this.user]);

  AuthUser? user;
  AppFailure? fail;
  final _changes = StreamController<AuthUser?>.broadcast();

  void emit(AuthUser? next) => _changes.add(user = next);

  @override
  Stream<AuthUser?> watchUser() async* {
    yield user;
    yield* _changes.stream;
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    if (fail != null) throw fail!;
    emit(const AuthUser(id: 'u1', phoneVerified: true));
  }

  @override
  Future<bool> signUpWithEmail(String email, String password) async => true;
  @override
  Future<void> sendPhoneOtp(String phone) async {}
  @override
  Future<void> verifyPhoneOtp(String phone, String code) async =>
      emit(const AuthUser(id: 'u1', phoneVerified: true));
  @override
  Future<void> signInWithProvider(SocialProvider provider) async {}
  @override
  Future<void> signOut() async => emit(null);
}

class FakeProfiles implements ProfileRepository {
  FakeProfiles({Profile? profile, this.consented = true})
    : profile = profile ?? complete;

  static final complete = Profile(
    userId: 'u1',
    fullName: 'Sam Test',
    gender: Gender.female,
    emergencyName: 'Ali',
    emergencyPhone: '+971500000000',
    dob: DateTime.utc(1990, 1, 1),
  );

  Profile profile;
  bool consented;
  AppFailure? fail;

  @override
  Future<Profile> load(String userId) async {
    if (fail != null) throw fail!;
    return profile;
  }

  @override
  Future<void> save(Profile next) async => profile = next;
  @override
  Future<String> uploadPhoto(String userId, Uint8List bytes) async =>
      '$userId/avatar.jpg';
  @override
  Future<bool> hasCurrentConsents() async => consented;
  @override
  Future<void> acceptConsents() async => consented = true;
}

class FakeGyms implements GymRepository {
  static const falcon = Gym(
    id: 'g1',
    nameEn: 'Falcon Fitness',
    nameAr: 'فالكون للياقة',
    emirate: Emirate.dubai,
    city: 'Dubai',
    area: 'Deira',
    lat: 25.2,
    lng: 55.3,
    openNow: true,
    amenities: ['pool'],
  );

  List<Gym> gyms = [falcon];
  AppFailure? fail;
  final searches = <GymFilter>[];
  final saved = <String>{};

  @override
  Future<List<Gym>> search(GymFilter filter) async {
    searches.add(filter);
    if (fail != null) throw fail!;
    return gyms;
  }

  @override
  Future<GymDetail> detail(String id) async => const GymDetail(
    gym: falcon,
    hours: [GymHours(weekday: 1, opens: '06:00:00', closes: '23:00:00')],
    rules: [GymRule(kind: 'women_only', starts: '10:00', ends: '12:00')],
  );

  @override
  Future<Set<String>> favouriteIds() async => {...saved};
  @override
  Future<List<Gym>> favourites() async =>
      gyms.where((g) => saved.contains(g.id)).toList();
  @override
  Future<void> setFavourite(String id, bool on) async =>
      on ? saved.add(id) : saved.remove(id);
}

class FakeBilling implements BillingRepository {
  static const roam8 = Plan(
    id: 'p8',
    code: 'roam_8',
    nameEn: 'Roam 8',
    nameAr: 'روم 8',
    priceFils: 29900,
    visits: 8,
    durationDays: 30,
    autoRenew: true,
    freezeAllowed: true,
  );

  Subscription? current;
  AppFailure? checkoutFailure;
  final calls = <String>[];
  List<Invoice> issued = [];

  static Subscription active({
    bool cancelled = false,
    SubscriptionStatus status = SubscriptionStatus.active,
  }) => Subscription(
    id: 's1',
    planId: 'p8',
    status: status,
    endsAt: DateTime.utc(2027, 1, 4),
    visitsLeft: 8,
    cancelAtPeriodEnd: cancelled,
  );

  @override
  Future<List<Plan>> plans() async => [roam8];
  @override
  Future<Subscription?> currentSubscription() async => current;

  @override
  Future<Checkout> startCheckout(String planCode) async {
    if (checkoutFailure != null) throw checkoutFailure!;
    calls.add('checkout $planCode');
    return Checkout(
      paymentId: 'pay1',
      amountFils: 29900,
      url: Uri.parse('mock://checkout/pay1'),
    );
  }

  @override
  Future<void> completeMockPayment(
    String paymentId, {
    required bool success,
  }) async {
    calls.add('pay $success');
    if (success) current = active();
  }

  @override
  Future<void> cancelRenewal() async {
    calls.add('cancel');
    current = active(cancelled: true);
  }

  @override
  Future<void> resumeRenewal() async {
    calls.add('resume');
    current = active();
  }

  @override
  Future<void> freeze(int days) async {
    calls.add('freeze $days');
    current = active(status: SubscriptionStatus.frozen);
  }

  @override
  Future<List<Invoice>> invoices() async => issued;
}
