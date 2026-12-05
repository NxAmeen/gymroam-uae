import 'package:auth_feature/auth_feature.dart';
import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:member_app/app.dart';
import 'package:member_app/features/discovery/domain/location_service.dart';
import 'package:member_app/features/discovery/presentation/providers.dart';

import 'package:member_app/features/billing/providers.dart';

import 'fakes.dart';

class FakeLocation implements LocationService {
  FakeLocation({this.denied = false});
  final bool denied;

  @override
  Future<({double lat, double lng})> current() async {
    if (denied) throw LocationUnavailable();
    return (lat: 25.0, lng: 55.0);
  }
}

final opened = <Uri>[];

Future<ProviderContainer> explore(
  WidgetTester tester,
  FakeGyms gyms, {
  bool denied = false,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      authRepositoryProvider.overrideWithValue(
        FakeAuth(const AuthUser(id: 'u1', phoneVerified: true)),
      ),
      profileRepositoryProvider.overrideWithValue(FakeProfiles()),
      billingRepositoryProvider.overrideWithValue(FakeBilling()),
      gymRepositoryProvider.overrideWithValue(gyms),
      locationServiceProvider.overrideWithValue(FakeLocation(denied: denied)),
      openLinkProvider.overrideWithValue((uri) async => opened.add(uri)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const MemberApp()),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Explore'));
  await tester.pumpAndSettle();
  return container;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists gyms and searches by text without location', (
    tester,
  ) async {
    final gyms = FakeGyms();
    await explore(tester, gyms);
    expect(find.text('Falcon Fitness'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search')), 'deira');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(gyms.searches.last.query, 'deira');
    expect(gyms.searches.last.lat, isNull);
  });

  testWidgets('filter chips and sheet narrow the search', (tester) async {
    final gyms = FakeGyms();
    await explore(tester, gyms);
    await tapText(tester, 'Open now');
    await tapText(tester, 'Filters');
    await tapText(tester, 'Sharjah');
    await tapText(tester, 'Premium');
    await tester.ensureVisible(find.text('Apply'));
    await tapText(tester, 'Apply');
    expect(gyms.searches.last.openNow, isTrue);
    expect(gyms.searches.last.emirate, Emirate.sharjah);
    expect(gyms.searches.last.tier, GymTier.premium);
  });

  testWidgets('denied location keeps the list and explains', (tester) async {
    final gyms = FakeGyms();
    await explore(tester, gyms, denied: true);
    await tapText(tester, 'Near me');
    expect(
      find.text('Location is off. Search by city or area instead.'),
      findsOneWidget,
    );
    expect(find.text('Falcon Fitness'), findsOneWidget);
    expect(gyms.searches.last.lat, isNull);
  });

  testWidgets('nothing nearby offers a wider radius', (tester) async {
    final gyms = FakeGyms()..gyms = [];
    await explore(tester, gyms);
    await tapText(tester, 'Near me');
    expect(gyms.searches.last.radiusM, 25000);
    await tapText(tester, 'Search a wider area');
    expect(gyms.searches.last.radiusM, 100000);
  });

  testWidgets('a failed search offers retry', (tester) async {
    final gyms = FakeGyms()..fail = const AppFailure(FailureKind.network);
    await explore(tester, gyms);
    expect(find.text('You are offline'), findsOneWidget);
    gyms.fail = null;
    await tapText(tester, 'Try again');
    expect(find.text('Falcon Fitness'), findsOneWidget);
  });

  testWidgets('map shows the gyms and attributes the tiles', (tester) async {
    await explore(tester, FakeGyms());
    await tester.tap(find.byTooltip('Map'));
    await tester.pump();
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
  });

  testWidgets('detail shows hours and rules, directions and saving', (
    tester,
  ) async {
    final gyms = FakeGyms();
    await explore(tester, gyms);
    await tapText(tester, 'Falcon Fitness');
    expect(find.textContaining('06:00 - 23:00'), findsOneWidget);
    expect(find.textContaining('Women-only hours · Every day'), findsOneWidget);
    expect(find.textContaining('1 visit'), findsOneWidget);

    await tapText(tester, 'Directions');
    expect(opened.single.toString(), contains('25.2%2C55.3'));

    await tester.tap(find.byKey(const Key('favourite')));
    await tester.pumpAndSettle();
    expect(gyms.saved, {'g1'});
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'Trips');
    expect(find.text('Falcon Fitness'), findsOneWidget);
  });

  testWidgets('Arabic shows Arabic gym names', (tester) async {
    final container = await explore(tester, FakeGyms());
    container.read(localeProvider.notifier).set(const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('فالكون للياقة'), findsOneWidget);
  });
}
