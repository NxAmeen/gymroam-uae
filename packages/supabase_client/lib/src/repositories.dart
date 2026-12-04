import 'dart:typed_data';

import 'package:domain_models/domain_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'failures.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, {required this.redirectUrl});

  final SupabaseClient _client;

  /// Deep link (mobile) or page URL (web) that OAuth and email links return to.
  final String redirectUrl;

  GoTrueClient get _auth => _client.auth;

  @override
  Stream<AuthUser?> watchUser() async* {
    AuthUser? map(User? u) => u == null
        ? null
        : AuthUser(
            id: u.id,
            email: u.email,
            phoneVerified: u.phoneConfirmedAt != null,
          );
    var last = map(_auth.currentUser);
    yield last;
    await for (final change in _auth.onAuthStateChange) {
      final next = map(change.session?.user);
      if (next?.id != last?.id || next?.phoneVerified != last?.phoneVerified) {
        yield last = next;
      }
    }
  }

  @override
  Future<void> signInWithEmail(String email, String password) =>
      guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<bool> signUpWithEmail(String email, String password) =>
      guard(() async {
        final response = await _auth.signUp(
          email: email,
          password: password,
          emailRedirectTo: redirectUrl,
        );
        return response.session == null;
      });

  @override
  Future<void> sendPhoneOtp(String phone) => guard(() async {
    if (_auth.currentUser == null) {
      await _auth.signInWithOtp(phone: phone);
    } else {
      await _auth.updateUser(UserAttributes(phone: phone));
    }
  });

  @override
  Future<void> verifyPhoneOtp(String phone, String code) => guard(
    () => _auth.verifyOTP(
      phone: phone,
      token: code,
      type: _auth.currentUser == null ? OtpType.sms : OtpType.phoneChange,
    ),
  );

  @override
  Future<void> signInWithProvider(SocialProvider provider) => guard(
    () => _auth.signInWithOAuth(switch (provider) {
      SocialProvider.google => OAuthProvider.google,
      SocialProvider.apple => OAuthProvider.apple,
    }, redirectTo: redirectUrl),
  );

  @override
  Future<void> signOut() => guard(() => _auth.signOut());
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Profile> load(String userId) => guard(() async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('user_id', userId)
        .single();
    return Profile.fromJson(row);
  });

  @override
  Future<void> save(Profile profile) => guard(() async {
    // Only the columns the database lets a user change.
    final json = profile.toJson();
    await _client
        .from('profiles')
        .update({
          for (final column in const [
            'full_name',
            'gender',
            'emergency_name',
            'emergency_phone',
            'photo_path',
            'locale',
          ])
            column: json[column],
          'dob': profile.dob?.toIso8601String().substring(0, 10),
        })
        .eq('user_id', profile.userId);
  });

  @override
  Future<String> uploadPhoto(String userId, Uint8List bytes) => guard(() async {
    final path = '$userId/avatar.jpg';
    await _client.storage
        .from('profile-photos')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );
    return path;
  });

  @override
  Future<bool> hasCurrentConsents() =>
      guard(() async => await _client.rpc('has_current_consents') as bool);

  @override
  Future<void> acceptConsents() => guard(() async {
    final versions = await _client.rpc('current_consent_versions');
    await _client.rpc('accept_consents', params: {'p_versions': versions});
  });
}
