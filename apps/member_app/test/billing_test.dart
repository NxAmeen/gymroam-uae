import 'package:auth_feature/auth_feature.dart';
import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:member_app/app.dart';
import 'package:member_app/features/billing/invoice_pdf.dart';
import 'package:member_app/features/billing/providers.dart';
import 'package:member_app/features/discovery/presentation/providers.dart';

import 'fakes.dart';

final invoice = Invoice(
  id: 'i1',
  number: 7,
  netFils: 28476,
  vatFils: 1424,
  totalFils: 29900,
  buyerName: 'Sam Test',
  description: 'Roam 8',
  createdAt: DateTime.utc(2026, 12, 5),
  seller: const {'name': 'DRAFT - legal entity not set'},
);
final shared = <Invoice>[];

Future<void> start(WidgetTester tester, FakeBilling billing) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuth(const AuthUser(id: 'u1', phoneVerified: true)),
        ),
        profileRepositoryProvider.overrideWithValue(FakeProfiles()),
        gymRepositoryProvider.overrideWithValue(FakeGyms()),
        billingRepositoryProvider.overrideWithValue(billing),
        shareInvoiceProvider.overrideWithValue((i) async => shared.add(i)),
      ],
      child: const MemberApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) =>
    tap(tester, find.text(text));

Future<void> choosePlan(WidgetTester tester) async {
  await tapText(tester, 'View plans');
  await tap(tester, find.byKey(const Key('buy_roam_8')));
}

void main() {
  testWidgets('purchase: price confirmed, paid, plan shown', (tester) async {
    final billing = FakeBilling();
    await start(tester, billing);
    await choosePlan(tester);
    expect(find.textContaining('AED 299.00'), findsWidgets);
    expect(find.textContaining('Includes 5% VAT'), findsOneWidget);
    await tapText(tester, 'Continue to payment');
    await tapText(tester, 'Pay');
    expect(billing.calls, ['checkout roam_8', 'pay true']);
    expect(find.text('Current plan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('8 visits left'), findsOneWidget);
  });

  testWidgets('a declined payment leaves no plan', (tester) async {
    final billing = FakeBilling();
    await start(tester, billing);
    await choosePlan(tester);
    await tapText(tester, 'Continue to payment');
    await tapText(tester, 'Decline');
    expect(billing.calls.last, 'pay false');
    expect(find.text('Payment was not completed.'), findsOneWidget);
    expect(billing.current, isNull);
  });

  testWidgets('backing out of the confirmation starts nothing', (tester) async {
    final billing = FakeBilling();
    await start(tester, billing);
    await choosePlan(tester);
    await tapText(tester, 'Cancel');
    expect(billing.calls, isEmpty);
  });

  testWidgets('a server rule is explained', (tester) async {
    final billing = FakeBilling()
      ..checkoutFailure = const AppFailure(
        FailureKind.validation,
        '{error: PHONE_REQUIRED}',
      );
    await start(tester, billing);
    await choosePlan(tester);
    await tapText(tester, 'Continue to payment');
    expect(find.text('Verify your phone first.'), findsOneWidget);
  });

  testWidgets('cancel, resume and freeze', (tester) async {
    final billing = FakeBilling()..current = FakeBilling.active();
    await start(tester, billing);
    await tapText(tester, 'My subscription');
    await tapText(tester, 'Cancel renewal');
    await tapText(tester, 'Confirm');
    await tapText(tester, 'Resume renewal');
    await tapText(tester, 'Freeze plan');
    await tapText(tester, 'Confirm');
    expect(billing.calls, ['cancel', 'resume', 'freeze 7']);
    expect(find.text('Freeze plan'), findsNothing);
  });

  testWidgets('invoices can be shared', (tester) async {
    shared.clear();
    final billing = FakeBilling()..issued = [invoice];
    await start(tester, billing);
    await tapText(tester, 'Profile');
    await tapText(tester, 'Invoices');
    expect(find.textContaining('INV-000007'), findsOneWidget);
    await tap(tester, find.byTooltip('Share PDF'));
    expect(shared.single.id, 'i1');
  });

  test('the PDF is a draft until there is a tax number', () async {
    expect(invoiceTitle(invoice), 'Invoice (draft)');
    final bytes = await buildInvoicePdf(invoice);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
