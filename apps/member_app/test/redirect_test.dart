import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:member_app/features/auth/domain/redirect.dart';

import 'fakes.dart';

const incomplete = Profile(userId: 'u1');

Session session({bool phone = true, Profile? profile, bool consented = true}) =>
    Session(
      user: AuthUser(id: 'u1', phoneVerified: phone),
      profile: profile ?? FakeProfiles.complete,
      consentsAccepted: consented,
    );

void main() {
  test('gates apply in order', () {
    const out = Session.signedOut();
    expect(redirectFor(null, '/home'), '/splash');
    expect(redirectFor(out, '/home'), '/sign-in');
    expect(redirectFor(out, '/sign-in'), isNull);
    expect(redirectFor(out, '/phone'), isNull);
    expect(
      redirectFor(session(phone: false, profile: incomplete), '/home'),
      '/phone',
    );
    expect(
      redirectFor(session(profile: incomplete, consented: false), '/home'),
      '/profile-setup',
    );
    expect(redirectFor(session(consented: false), '/home'), '/waiver');
    expect(redirectFor(session(), '/waiver'), '/home');
    expect(redirectFor(session(), '/profile'), isNull);
  });

  test('a missing photo does not block the app', () {
    expect(FakeProfiles.complete.hasPhoto, isFalse);
    expect(redirectFor(session(), '/home'), isNull);
  });
}
