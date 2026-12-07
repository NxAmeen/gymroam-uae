import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_portal/features/gyms/providers.dart';
import 'package:web_portal/features/portal/admin.dart';
import 'package:web_portal/features/portal/common.dart';

import 'gyms_test.dart' show FakeAdminGyms;

/// Only [list] is used: these tests read the screens and press nothing.
class FakeRows implements PortalRepository {
  @override
  Future<List<DbRow>> list(PortalList list, {String? search}) async =>
      switch (list) {
        PortalList.plans => [
          {
            'name_en': 'Roam 16',
            'price_fils': 54900,
            'visits': 16,
            'duration_days': 30,
            'active': true,
          },
          {'name_en': 'Corporate', 'duration_days': 365, 'active': false},
        ],
        PortalList.members => [
          {'full_name': 'Zee', 'role': 'platform_admin'},
        ],
        _ => [],
      };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> open(WidgetTester tester, String section) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adminGymRepositoryProvider.overrideWithValue(FakeAdminGyms()),
        portalRepositoryProvider.overrideWithValue(FakeRows()),
      ],
      child: const MaterialApp(
        localizationsDelegates: localizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AdminScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byType(DrawerButton));
  await tester.pumpAndSettle();
  await tester.tap(find.text(section));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a plan says what its numbers are and whether it is on sale', (
    tester,
  ) async {
    await open(tester, 'Plans');
    expect(
      find.text('AED 549.00 · 16 visits, valid 30 days · Active'),
      findsOneWidget,
    );
    expect(find.text('Days: 365 · Inactive'), findsOneWidget);
  });

  testWidgets('a member role is shown in words', (tester) async {
    await open(tester, 'Members');
    expect(find.text('Platform admin'), findsOneWidget);
    expect(find.textContaining('platform_admin'), findsNothing);
  });
}
