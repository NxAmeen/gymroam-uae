import 'package:core/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

AppFailure toFailure(Object error) => switch (error) {
  AppFailure() => error,
  AuthRetryableFetchException() => AppFailure(FailureKind.network, '$error'),
  AuthException() => AppFailure(FailureKind.auth, error.message),
  PostgrestException() => AppFailure(FailureKind.validation, error.message),
  StorageException() => AppFailure(FailureKind.validation, error.message),
  FunctionException() => AppFailure(
    error.status >= 500 ? FailureKind.unknown : FailureKind.validation,
    '$error',
  ),
  _ => AppFailure(
    // http.ClientException and SocketException, without depending on dart:io.
    '$error'.contains('ClientException') || '$error'.contains('SocketException')
        ? FailureKind.network
        : FailureKind.unknown,
    '$error',
  ),
};

Future<T> guard<T>(Future<T> Function() run) async {
  try {
    return await run();
  } catch (error) {
    throw toFailure(error);
  }
}
