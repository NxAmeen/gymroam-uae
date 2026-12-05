import 'package:auth_feature/auth_feature.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:domain_models/domain_models.dart';

import '../checkin/providers.dart';

/// Push is off unless the Firebase settings are passed to the build, so the
/// app runs without a Firebase project.
const firebaseEnabled = bool.fromEnvironment('FIREBASE_ENABLED');

/// Gets this phone's token and gives it to the server. Runs once a member is
/// signed in; a refusal or failure only means no push, never a blocked app.
final pushSetupProvider = FutureProvider<void>((ref) async {
  final user = await ref.watch(userProvider.future);
  if (user == null || !firebaseEnabled) return;
  await registerForPush(
    ref.read(checkinRepositoryProvider),
    ref.read(deviceIdProvider.future),
    platform: ref.read(platformNameProvider),
  );
});

Future<void> registerForPush(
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
  if (settings.authorizationStatus == AuthorizationStatus.denied) return;
  final id = await deviceId;
  Future<void> send(String token) =>
      repository.registerPushToken(deviceId: id, token: token);
  // The newer register() API gives an installation ID, not the registration
  // token that the HTTP v1 sender needs. Verify on a device before removing this.
  // ignore: deprecated_member_use
  final token = await messaging.getToken();
  if (token != null) await send(token);
  // ignore: deprecated_member_use
  messaging.onTokenRefresh.listen(send);
}
