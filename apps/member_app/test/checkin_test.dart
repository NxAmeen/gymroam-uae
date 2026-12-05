import 'package:core/core.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:member_app/features/checkin/providers.dart';
import 'package:member_app/features/checkin/qr_pass.dart';
import 'package:member_app/features/discovery/domain/location_service.dart';
import 'package:member_app/features/discovery/presentation/providers.dart';
import 'package:qr_flutter/qr_flutter.dart';

class NoLocation implements LocationService {
  @override
  Future<({double lat, double lng})> current() async =>
      throw LocationUnavailable();
}

class FakeCheckin implements CheckinRepository {
  int issued = 0;
  bool otherPhone = false;

  @override
  Future<QrPass> issuePass({
    required String deviceId,
    required String platform,
    double? lat,
    double? lng,
  }) async {
    if (otherPhone) {
      throw const AppFailure(FailureKind.validation, 'WRONG_DEVICE');
    }
    return QrPass(token: 'token-${++issued}', expiresAt: DateTime.now());
  }

  @override
  Future<void> useThisDevice({
    required String deviceId,
    required String platform,
  }) async => otherPhone = false;
  @override
  Future<void> registerPushToken({
    required String deviceId,
    required String token,
  }) async {}
  @override
  Future<List<ManualRequest>> manualRequests() async => const [];
  @override
  Future<void> answerManualRequest(String id, {required bool accept}) async {}
  @override
  Future<List<Visit>> history() async => const [];
}

Future<void> show(WidgetTester tester, FakeCheckin repository) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        checkinRepositoryProvider.overrideWithValue(repository),
        deviceIdProvider.overrideWith((ref) async => 'device-id-for-tests'),
        platformNameProvider.overrideWithValue('android'),
        brightnessProvider.overrideWithValue((_) async {}),
        locationServiceProvider.overrideWithValue(NoLocation()),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: QrPassView()),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('shows a code without location and replaces it', (tester) async {
    final repository = FakeCheckin();
    await show(tester, repository);
    expect(find.byType(QrImageView), findsOneWidget);

    await tester.pump(passRefresh);
    await tester.pump();
    expect(repository.issued, 2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('offers to move the pass to this phone', (tester) async {
    await show(tester, FakeCheckin()..otherPhone = true);
    expect(find.byType(QrImageView), findsNothing);

    await tester.tap(find.text('Use this phone'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(QrImageView), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
