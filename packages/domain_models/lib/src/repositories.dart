import 'dart:typed_data';

import 'enums.dart';
import 'profile.dart';

class AuthUser {
  const AuthUser({required this.id, required this.phoneVerified, this.email});

  final String id;
  final String? email;
  final bool phoneVerified;
}

/// All methods throw AppFailure.
abstract interface class AuthRepository {
  /// Emits the current user at once, then on every change.
  Stream<AuthUser?> watchUser();
  Future<void> signInWithEmail(String email, String password);

  /// Returns true when the user must confirm their email before signing in.
  Future<bool> signUpWithEmail(String email, String password);

  /// Signs in by phone, or adds a phone to the signed-in account.
  Future<void> sendPhoneOtp(String phone);
  Future<void> verifyPhoneOtp(String phone, String code);
  Future<void> signInWithProvider(SocialProvider provider);
  Future<void> signOut();
}

/// All methods throw AppFailure.
abstract interface class ProfileRepository {
  Future<Profile> load(String userId);
  Future<void> save(Profile profile);
  Future<String> uploadPhoto(String userId, Uint8List bytes);
  Future<bool> hasCurrentConsents();
  Future<void> acceptConsents();
}
