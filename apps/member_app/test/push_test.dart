import 'package:flutter_test/flutter_test.dart';
import 'package:member_app/features/push/push.dart';

void main() {
  test('push is off until Firebase settings are supplied', () {
    // Plain test runs do not pass --dart-define, so the app must not try Firebase.
    expect(firebaseEnabled, isFalse);
  });
}
