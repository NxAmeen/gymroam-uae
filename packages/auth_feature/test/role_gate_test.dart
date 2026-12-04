import 'dart:typed_data';

import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

class Auth implements AuthRepository {
  Auth(this.user);
  final AuthUser? user;
  @override
  Stream<AuthUser?> watchUser() => Stream.value(user);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Profiles implements ProfileRepository {
  Profiles(this.role);
  final UserRole role;
  @override
  Future<Profile> load(String userId) async =>
      Profile(userId: userId, role: role);
  @override
  Future<bool> hasCurrentConsents() async => false;
  @override
  Future<void> save(Profile profile) async {}
  @override
  Future<String> uploadPhoto(String userId, Uint8List bytes) async => '';
  @override
  Future<void> acceptConsents() async {}
}

Future<void> pump(WidgetTester tester, AuthUser? user, UserRole role) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(Auth(user)),
        profileRepositoryProvider.overrideWithValue(Profiles(role)),
      ],
      child: MaterialApp(
        localizationsDelegates: localizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RoleGate(
          allowed: const {UserRole.gymStaff},
          builder: (_) => const Text('inside'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const user = AuthUser(id: 'u1', phoneVerified: false);

  testWidgets('signed out sees email sign-in only', (tester) async {
    await pump(tester, null, UserRole.member);
    expect(find.byKey(const Key('signIn')), findsOneWidget);
    expect(find.text('Create account'), findsNothing);
    expect(find.text('Continue with Google'), findsNothing);
  });

  testWidgets('wrong role has no access', (tester) async {
    await pump(tester, user, UserRole.member);
    expect(find.text('No access'), findsOneWidget);
    expect(find.text('inside'), findsNothing);
  });

  testWidgets('allowed role gets in', (tester) async {
    await pump(tester, user, UserRole.gymStaff);
    expect(find.text('inside'), findsOneWidget);
  });
}
