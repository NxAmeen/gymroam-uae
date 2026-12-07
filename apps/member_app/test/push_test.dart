import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:member_app/features/checkin/providers.dart';
import 'package:member_app/features/checkin/qr_pass.dart';
import 'package:member_app/features/discovery/presentation/providers.dart';
import 'package:member_app/features/push/push.dart';

import 'checkin_test.dart' show FakeCheckin, NoLocation;
import 'fakes.dart';

void main() {
  test('push is off until Firebase settings are supplied', () {
    // Plain test runs do not pass --dart-define, so the app must not try Firebase.
    expect(firebaseEnabled, isFalse);
  });

  // The server only accepts a token for the phone bound to the member, and the
  // first QR pass is what binds it.
  testWidgets('registers again once the QR pass has bound this phone', (
    tester,
  ) async {
    var registrations = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(const AuthUser(id: 'u1', phoneVerified: true)),
          ),
          firebaseEnabledProvider.overrideWithValue(true),
          pushRegistrarProvider.overrideWithValue((
            _,
            _, {
            required platform,
          }) async {
            registrations++;
            return () async {};
          }),
          checkinRepositoryProvider.overrideWithValue(FakeCheckin()),
          deviceIdProvider.overrideWith((ref) async => 'device-id-for-tests'),
          platformNameProvider.overrideWithValue('android'),
          brightnessProvider.overrideWithValue((_) async {}),
          locationServiceProvider.overrideWithValue(NoLocation()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) {
              ref.watch(pushSetupProvider);
              return const Scaffold(body: QrPassView());
            },
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(registrations, 2, reason: 'at sign-in, then after the first pass');

    // Later codes from the same phone do not register again.
    await tester.pump(passRefresh);
    await tester.pump();
    expect(registrations, 2);
    await tester.pumpWidget(const SizedBox());
  });
}
