import 'package:auth_feature/auth_feature.dart';
import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:member_app/features/support/delete_account_screen.dart';
import 'package:member_app/features/support/providers.dart';
import 'package:member_app/features/support/ticket_form.dart';

import 'fakes.dart';

class FakeSupport implements SupportRepository {
  final sent = <(String, String?)>[];
  int deletions = 0;
  AppFailure? fail;

  @override
  Future<List<Ticket>> tickets() async => const [];

  @override
  Future<void> submit(String text, {String? gymId}) async =>
      sent.add((text, gymId));

  @override
  Future<void> deleteAccount() async {
    if (fail != null) throw fail!;
    deletions++;
  }
}

Future<void> show(WidgetTester tester, FakeSupport support, Widget home) =>
    tester.pumpWidget(
      ProviderScope(
        overrides: [
          supportRepositoryProvider.overrideWithValue(support),
          authRepositoryProvider.overrideWithValue(FakeAuth()),
        ],
        child: MaterialApp(
          localizationsDelegates: localizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );

void main() {
  testWidgets('reports a refused entry for the gym', (tester) async {
    final support = FakeSupport();
    await show(tester, support, const TicketForm(gymId: 'g1'));
    await tester.tap(find.text('Send'));
    await tester.pump();
    expect(support.sent, isEmpty);

    await tester.enterText(find.byKey(const Key('ticketText')), 'Turned away');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(support.sent, [('Turned away', 'g1')]);
  });

  testWidgets('deletes only after the member confirms', (tester) async {
    final support = FakeSupport();
    await show(tester, support, const DeleteAccountScreen());
    await tester.tap(find.byKey(const Key('deleteAccount')));
    await tester.pump();
    expect(support.deletions, 0);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.byKey(const Key('deleteAccount')));
    await tester.pump();
    expect(support.deletions, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
