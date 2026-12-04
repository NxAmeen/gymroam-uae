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
