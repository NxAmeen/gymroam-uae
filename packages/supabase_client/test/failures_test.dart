import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_client/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('errors map to the failure the user should see', () {
    expect(toFailure(AuthException('bad')).kind, FailureKind.auth);
    expect(toFailure(AuthRetryableFetchException()).kind, FailureKind.network);
    expect(
      toFailure(const PostgrestException(message: 'UNDERAGE')).kind,
      FailureKind.validation,
    );
    expect(toFailure('ClientException: x').kind, FailureKind.network);
    expect(toFailure(StateError('x')).kind, FailureKind.unknown);
  });
}
