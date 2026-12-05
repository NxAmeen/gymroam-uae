import 'package:auth_feature/auth_feature.dart';
import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:member_app/app.dart';

import 'package:member_app/features/discovery/presentation/providers.dart';

import 'package:member_app/features/billing/providers.dart';

import 'fakes.dart';

const user = AuthUser(id: 'u1', phoneVerified: true);
const emptyHome = 'You have no active plan.';

Future<ProviderContainer> start(
  WidgetTester tester,
  FakeAuth auth,
  FakeProfiles profiles,
) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      profileRepositoryProvider.overrideWithValue(profiles),
      billingRepositoryProvider.overrideWithValue(FakeBilling()),
      gymRepositoryProvider.overrideWithValue(FakeGyms()),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const MemberApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> signIn(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('email')), 'a@example.com');
  await tester.enterText(find.byKey(const Key('password')), 'password1');
  await tapKey(tester, 'signIn');
}

void main() {
  testWidgets('sign-in validates input and shows a failure', (tester) async {
    final auth = FakeAuth()..fail = const AppFailure(FailureKind.auth);
    await start(tester, auth, FakeProfiles());
    await tapKey(tester, 'signIn');
    expect(find.text('Enter a valid email'), findsOneWidget);
    await signIn(tester);
    expect(find.text('Sign-in failed. Check your details.'), findsOneWidget);
  });

  testWidgets('signing in reaches the five tabs', (tester) async {
    await start(tester, FakeAuth(), FakeProfiles());
    await signIn(tester);
    for (final tab in ['Home', 'Explore', 'Trips', 'Profile']) {
      expect(find.text(tab), findsWidgets);
    }
    await tapKey(tester, 'checkInButton');
    expect(find.text('View plans'), findsOneWidget);
  });

  testWidgets('an under-18 date of birth is refused', (tester) async {
    final profiles = FakeProfiles(
      profile: FakeProfiles.complete.copyWith(
        dob: DateTime.utc(2020, 1, 1),
        emergencyName: null,
      ),
    );
    await start(tester, FakeAuth(user), profiles);
    await tester.enterText(find.byKey(const Key('emergencyName')), 'Ali');
    await tapKey(tester, 'saveProfile');
    expect(find.text('You must be 18 or older.'), findsOneWidget);
    expect(profiles.profile.emergencyName, isNull);
  });

  testWidgets('profile setup then waiver then home', (tester) async {
    final profiles = FakeProfiles(
      profile: FakeProfiles.complete.copyWith(emergencyName: null),
      consented: false,
    );
    await start(tester, FakeAuth(user), profiles);
    await tester.enterText(find.byKey(const Key('emergencyName')), 'Ali');
    await tapKey(tester, 'saveProfile');

    expect(find.text('Terms and waiver'), findsOneWidget);
    final accept = find.byKey(const Key('acceptButton'));
    expect(tester.widget<FilledButton>(accept).onPressed, isNull);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tapKey(tester, 'acceptButton');
    expect(find.text(emptyHome), findsOneWidget);
  });

  testWidgets('a network failure offers retry', (tester) async {
    final profiles = FakeProfiles()
      ..fail = const AppFailure(FailureKind.network);
    await start(tester, FakeAuth(user), profiles);
    expect(find.text('You are offline'), findsOneWidget);

    profiles.fail = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text(emptyHome), findsOneWidget);
  });

  testWidgets('Arabic mirrors the layout', (tester) async {
    final container = await start(tester, FakeAuth(user), FakeProfiles());
    container.read(localeProvider.notifier).set(const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('Home'), findsNothing);
    expect(
      Directionality.of(tester.element(find.byKey(const Key('checkInButton')))),
      TextDirection.rtl,
    );
  });
}
