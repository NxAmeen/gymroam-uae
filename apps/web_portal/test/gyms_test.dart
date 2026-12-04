import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_portal/features/gyms/gyms_screen.dart';
import 'package:web_portal/features/gyms/providers.dart';

class FakeAdminGyms implements AdminGymRepository {
  final gyms = <Gym>[
    const Gym(
      id: 'g1',
      nameEn: 'Waiting Gym',
      nameAr: 'صالة',
      emirate: Emirate.ajman,
      city: 'Ajman',
      area: 'a',
      lat: 25.4,
      lng: 55.5,
      payoutFils: 2500,
      status: GymStatus.pending,
    ),
  ];
  Gym? saved;
  List<GymHours>? savedHours;

  @override
  Future<List<Gym>> list() async => [...gyms];
  @override
  Future<String> save(Gym gym) async {
    saved = gym;
    return 'g2';
  }

  @override
  Future<void> setStatus(String id, GymStatus status) async =>
      gyms[0] = gyms[0].copyWith(status: status);
  @override
  Future<List<GymHours>> hours(String id) async => [];
  @override
  Future<void> setHours(String id, List<GymHours> hours) async =>
      savedHours = hours;
  @override
  Future<void> addPhoto(String id, List<int> bytes, String ext) async {}
}

Future<void> pump(WidgetTester tester, FakeAdminGyms repository) async {
  tester.view.physicalSize = const Size(1200, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [adminGymRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(
        localizationsDelegates: localizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GymsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('saveGym')));
  await tester.tap(find.byKey(const Key('saveGym')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('approves then suspends a gym', (tester) async {
    await pump(tester, FakeAdminGyms());
    expect(find.textContaining('Pending approval'), findsOneWidget);
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Active'), findsOneWidget);
    await tester.tap(find.text('Suspend'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Suspended'), findsOneWidget);
  });

  testWidgets('adds a gym with payout in fils and daily hours', (tester) async {
    final repository = FakeAdminGyms();
    await pump(tester, repository);
    await tester.tap(find.text('Add gym'));
    await tester.pumpAndSettle();

    await save(tester);
    expect(repository.saved, isNull);
    expect(find.text('Required'), findsWidgets);

    for (final entry in {
      'nameEn': 'New',
      'nameAr': 'جديد',
      'city': 'Dubai',
      'area': 'Deira',
      'lat': '25.2',
      'lng': '55.3',
      'payout': '27.50',
      'opens': '07:00',
      'closes': '22:00',
    }.entries) {
      await tester.enterText(find.byKey(Key(entry.key)), entry.value);
    }
    await save(tester);
    expect(repository.saved!.id, isEmpty);
    expect(repository.saved!.payoutFils, 2750);
    expect(repository.savedHours, hasLength(7));
  });
}
