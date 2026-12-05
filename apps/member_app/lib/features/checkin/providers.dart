import 'dart:math';

import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:screen_brightness/screen_brightness.dart';

final checkinRepositoryProvider = Provider<CheckinRepository>(
  (ref) => throw UnimplementedError('checkinRepositoryProvider'),
);

/// A random id kept in secure storage. The server stores only its hash.
final deviceIdProvider = FutureProvider<String>((ref) async {
  const storage = FlutterSecureStorage();
  const key = 'gymroam_device_id';
  final saved = await storage.read(key: key);
  if (saved != null) return saved;
  final random = Random.secure();
  final id = List.generate(
    32,
    (_) => random.nextInt(16).toRadixString(16),
  ).join();
  await storage.write(key: key, value: id);
  return id;
});

final platformNameProvider = Provider<String>(
  (ref) => defaultTargetPlatform.name,
);

/// Full brightness while the code is shown, so scanners can read it.
final brightnessProvider = Provider<Future<void> Function(bool bright)>(
  (ref) => (bright) async {
    try {
      bright
          ? await ScreenBrightness.instance.setApplicationScreenBrightness(1)
          : await ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {
      // A convenience only; the pass works without it.
    }
  },
);

final manualRequestsProvider = FutureProvider.autoDispose<List<ManualRequest>>((
  ref,
) {
  ref.watch(userProvider);
  return ref.watch(checkinRepositoryProvider).manualRequests();
});

final historyProvider = FutureProvider.autoDispose<List<Visit>>(
  (ref) => ref.watch(checkinRepositoryProvider).history(),
);
