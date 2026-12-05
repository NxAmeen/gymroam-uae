import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

final receptionRepositoryProvider = Provider<ReceptionRepository>(
  (ref) => throw UnimplementedError('receptionRepositoryProvider'),
);

final myGymsProvider = FutureProvider<List<StaffGym>>(
  (ref) => ref.watch(receptionRepositoryProvider).myGyms(),
);

final todaysVisitsProvider = FutureProvider.autoDispose
    .family<List<Visit>, String>(
      (ref, gymId) =>
          ref.watch(receptionRepositoryProvider).todaysVisits(gymId),
    );

/// The camera view, replaceable in tests.
final cameraProvider = Provider<Widget Function(ValueChanged<String> onCode)>(
  (ref) =>
      (onCode) => MobileScanner(
        onDetect: (capture) {
          final code = capture.barcodes.firstOrNull?.rawValue;
          if (code != null) onCode(code);
        },
      ),
);
