import 'package:core/core.dart';
import 'package:localization/localization.dart';

String failureText(AppLocalizations l, Object error) {
  final kind = error is AppFailure ? error.kind : FailureKind.unknown;
  return switch (kind) {
    FailureKind.network => l.errorNetwork,
    FailureKind.auth => l.errorAuth,
    FailureKind.validation => l.errorValidation,
    FailureKind.unknown => l.errorUnknown,
  };
}
