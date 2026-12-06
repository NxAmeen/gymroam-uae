// A development preview: the member app with made-up data and a signed-in
// member, so every screen can be looked at without a backend or a login.
//
//   flutter run -t preview_main.dart -d web-server --web-port 8081
//
// Check-in and support need their own fakes and are not wired here.
import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:member_app/app.dart';
import 'package:member_app/features/billing/providers.dart';
import 'package:member_app/features/checkin/providers.dart';
import 'package:member_app/features/discovery/presentation/providers.dart';

import 'test/fakes.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuth(const AuthUser(id: 'u1', phoneVerified: true)),
        ),
        profileRepositoryProvider.overrideWithValue(FakeProfiles()),
        billingRepositoryProvider.overrideWithValue(
          FakeBilling()..current = FakeBilling.active(),
        ),
        gymRepositoryProvider.overrideWithValue(FakeGyms()),
        deviceIdProvider.overrideWith((ref) async => 'preview-device'),
        platformNameProvider.overrideWithValue('web'),
        brightnessProvider.overrideWithValue((_) async {}),
      ],
      child: const MemberApp(),
    ),
  );
}
