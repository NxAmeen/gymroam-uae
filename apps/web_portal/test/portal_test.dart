import 'package:domain_models/domain_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_portal/features/portal/common.dart';

void main() {
  test('writes a statement as CSV in dirhams and Dubai time', () {
    expect(
      statementCsv([
        {
          'visit_day': '2026-01-05',
          'at': '2026-01-05T04:30:00Z',
          'visit_cost': 1,
          'payout_fils': 2250,
        },
      ]),
      'date,time_dubai,visits,payout_aed\n2026-01-05,08:30,1,22.50',
    );
    expect(parseFils('179'), 17900);
    expect(parseFils('-1'), isNull);
    expect(parseFils('x'), isNull);
  });

  testWidgets('runs a row action and reloads, on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rows = <DbRow>[
      {'name': 'A long gym name that has to wrap on a small phone'},
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RecordList(
            load: () async => [...rows],
            title: (row) => '${row['name']}',
            actions: (row) => [
              RowAction('Resolve', (_) async {
                rows.clear();
                return true;
              }),
              RowAction('View statement', (_) async => false),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resolve'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing here yet.'), findsOneWidget);
  });
}
