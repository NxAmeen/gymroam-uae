enum FailureKind { network, auth, validation, unknown }

class AppFailure implements Exception {
  const AppFailure(this.kind, [this.detail]);

  final FailureKind kind;

  /// For logs only. Never shown to users, who get a localised message.
  final String? detail;

  @override
  String toString() => 'AppFailure(${kind.name}, $detail)';
}
