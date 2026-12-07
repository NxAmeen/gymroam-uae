import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:member_app/router.dart';

import 'app_test.dart' show start, user;
import 'fakes.dart';

void main() {
  testWidgets('gender and birth date cannot be changed once saved', (
    tester,
  ) async {
    final container = await start(tester, FakeAuth(user), FakeProfiles());
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your details'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextButton>(find.byKey(const Key('dob'))).onPressed,
      isNull,
    );
    expect(find.textContaining('Contact support'), findsOneWidget);
    // A birth date is meaningless without its year.
    expect(
      find.descendant(
        of: find.byKey(const Key('dob')),
        matching: find.textContaining(RegExp(r'\b(19|20)\d\d\b')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Save scrolls clear of the raised check-in button', (
    tester,
  ) async {
    final container = await start(tester, FakeAuth(user), FakeProfiles());
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your details'));
    await tester.pumpAndSettle();
    final form = find.byType(SingleChildScrollView).last;
    await tester.drag(form, const Offset(0, -2000));
    await tester.pumpAndSettle();
    // The button rises half its height (48) above the bottom bar.
    expect(
      tester.getRect(form).bottom -
          tester.getRect(find.byKey(const Key('saveProfile'))).bottom,
      greaterThanOrEqualTo(64),
    );
  });
}
