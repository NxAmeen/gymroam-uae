import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:member_app/app.dart';
import 'package:member_app/features/billing/providers.dart';
import 'package:member_app/features/checkin/providers.dart';
import 'package:member_app/features/discovery/presentation/providers.dart';
import 'package:member_app/features/support/providers.dart';
import 'package:member_app/router.dart';

import 'checkin_test.dart' show FakeCheckin, NoLocation;
import 'fakes.dart';
import 'support_test.dart' show FakeSupport;

const screens = [
  '/home',
  '/explore',
  '/check-in',
  '/trips',
  '/profile',
  '/plans',
  '/subscription',
  '/invoices',
  '/visits',
  '/gym/g1',
];

Future<ProviderContainer> start(
  WidgetTester tester, {
  required Size size,
  required String language,
  required ThemeMode theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      authRepositoryProvider.overrideWithValue(
        FakeAuth(const AuthUser(id: 'u1', phoneVerified: true)),
      ),
      profileRepositoryProvider.overrideWithValue(FakeProfiles()),
      billingRepositoryProvider.overrideWithValue(
        FakeBilling()..current = FakeBilling.active(),
      ),
      gymRepositoryProvider.overrideWithValue(FakeGyms()),
      checkinRepositoryProvider.overrideWithValue(FakeCheckin()),
      supportRepositoryProvider.overrideWithValue(FakeSupport()),
      deviceIdProvider.overrideWith((ref) async => 'device-id-for-tests'),
      platformNameProvider.overrideWithValue('android'),
      brightnessProvider.overrideWithValue((_) async {}),
      locationServiceProvider.overrideWithValue(NoLocation()),
      mapsEnabledProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  container.read(localeProvider.notifier).set(Locale(language));
  container.read(themeModeProvider.notifier).set(theme);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const MemberApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> go(
  WidgetTester tester,
  ProviderContainer container,
  String path,
) async {
  container.read(routerProvider).go(path);
  // The QR screen refreshes on a timer, so settling would never finish.
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  for (final language in ['en', 'ar']) {
    for (final (name, size) in [
      ('small phone', const Size(320, 568)),
      ('sideways phone', const Size(812, 375)),
      ('desktop', const Size(1280, 800)),
    ]) {
      testWidgets('every screen fits a $name with large text, $language', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final container = await start(
          tester,
          size: size,
          language: language,
          theme: ThemeMode.dark,
        );
        final problems = <String>[];
        for (final path in screens) {
          await go(tester, container, path);
          final error = tester.takeException();
          if (error != null) {
            problems.add('$path: ${'$error'.split('\n').first}');
          }
        }
        expect(problems, isEmpty);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('screens are right-to-left only in Arabic, $language', (
      tester,
    ) async {
      final container = await start(
        tester,
        size: const Size(400, 800),
        language: language,
        theme: ThemeMode.dark,
      );
      await go(tester, container, '/profile');
      expect(
        Directionality.of(tester.element(find.byType(ListView).last)),
        language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final theme in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('targets, labels and contrast, ${theme.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      final container = await start(
        tester,
        size: const Size(400, 900),
        language: 'en',
        theme: theme,
      );
      final problems = <String>[];
      for (final path in screens) {
        await go(tester, container, path);
        for (final guideline in [
          androidTapTargetGuideline,
          labeledTapTargetGuideline,
          textContrastGuideline,
        ]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) problems.add('$path: ${result.reason}');
        }
      }
      expect(problems, isEmpty);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  }
}
