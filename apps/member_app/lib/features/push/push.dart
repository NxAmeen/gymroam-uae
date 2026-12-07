import 'package:auth_feature/auth_feature.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:domain_models/domain_models.dart';

import '../checkin/providers.dart';

/// Push is off unless the Firebase settings are passed to the build, so the
/// app runs without a Firebase project.
const firebaseEnabled = bool.fromEnvironment('FIREBASE_ENABLED');

final firebaseEnabledProvider = Provider<bool>((ref) => firebaseEnabled);

/// Registers this phone and returns the way to stop listening for new tokens.
typedef PushRegistrar =
    Future<Future<void> Function()> Function(
      CheckinRepository repository,
      Future<String> deviceId, {
      required String platform,
    });

final pushRegistrarProvider = Provider<PushRegistrar>((ref) => registerForPush);

/// Changes each time the server issues a first pass to this phone.
final phoneBoundProvider = NotifierProvider<PhoneBound, int>(PhoneBound.new);

class PhoneBound extends Notifier<int> {
  @override
  int build() => 0;

  void bound() => state++;
}

/// Gets this phone's token and gives it to the server. Runs when a member signs
/// in, and again after a QR pass: the server only takes a token from the
/// member's bound phone, and the first pass is what binds it.
/// A refusal or failure only means no push, never a blocked app.
final pushSetupProvider = FutureProvider<void>((ref) async {
  ref.watch(phoneBoundProvider);
  final user = await ref.watch(userProvider.future);
  if (user == null || !ref.read(firebaseEnabledProvider)) return;
  final stop = await ref.read(pushRegistrarProvider)(
    ref.read(checkinRepositoryProvider),
    ref.read(deviceIdProvider.future),
    platform: ref.read(platformNameProvider),
  );
  if (ref.mounted) {
    ref.onDispose(stop);
  } else {
    await stop();
  }
});

Future<Future<void> Function()> registerForPush(
  CheckinRepository repository,
  Future<String> deviceId, {
  required String platform,
}) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
        appId: String.fromEnvironment('FIREBASE_APP_ID'),
        messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
        projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
      ),
    );
  }
  final messaging = FirebaseMessaging.instance;
  final settings = await messaging.requestPermission();
  if (settings.authorizationStatus == AuthorizationStatus.denied) {
    return () async {};
  }
  final id = await deviceId;
  Future<void> send(String token) =>
      repository.registerPushToken(deviceId: id, token: token);
  // The newer register() API gives an installation ID, not the registration
  // token that the HTTP v1 sender needs. Verify on a device before removing this.
  // ignore: deprecated_member_use
  final token = await messaging.getToken();
  if (token != null) await send(token);
  // ignore: deprecated_member_use
  final refreshes = messaging.onTokenRefresh.listen(send);
  return refreshes.cancel;
}
