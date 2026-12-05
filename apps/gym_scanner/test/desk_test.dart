import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_scanner/src/desk.dart';
import 'package:gym_scanner/src/providers.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

class FakeReception implements ReceptionRepository {
  final keys = <String>[];
  bool failConfirm = false;

  @override
  Future<DeskResult> scan(String gymId, String token) async => const DeskResult(
    result: 'pending',
    checkinId: 'c1',
    name: 'Sam Test',
    needsOverride: true,
  );

  @override
  Future<DeskResult> confirm(
    String checkinId, {
    required String idempotencyKey,
    required bool override,
  }) async {
    keys.add(idempotencyKey);
    if (failConfirm) throw const AppFailure(FailureKind.network);
    return const DeskResult(result: 'accepted', visitsLeft: 7);
  }

  @override
  Future<void> decline(String checkinId) async {}
  @override
  Future<List<StaffGym>> myGyms() async => const [];
  @override
  Future<List<Visit>> todaysVisits(String gymId) async => const [];
  @override
  Future<void> fileManualRequest(String gymId, String phone) async {}
  @override
  Future<void> reportIssue(String gymId, String text) async {}
}

void main() {
  testWidgets('needs the presence tick and retries with the same key', (
    tester,
  ) async {
    final reception = FakeReception()..failConfirm = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          receptionRepositoryProvider.overrideWithValue(reception),
          cameraProvider.overrideWithValue(
            (onCode) => TextButton(
              onPressed: () => onCode('code'),
              child: const Text('camera'),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Desk(gymId: 'g1')),
        ),
      ),
    );

    await tester.tap(find.text('Scan member code'));
    await tester.pump();
    await tester.tap(find.text('camera'));
    await tester.pumpAndSettle();
    expect(find.text('Sam Test'), findsOneWidget);

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(reception.keys, isEmpty);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('Sam Test'), findsOneWidget);

    reception.failConfirm = false;
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('Checked in'), findsOneWidget);
    expect(reception.keys, hasLength(2));
    expect(reception.keys.toSet(), hasLength(1));
  });
}
