import 'dart:async';

import 'package:design_system/design_system.dart';

/// Runs before every test file here. Tests must not fetch fonts from the
/// network or run looping shimmer, which would stop screens from settling.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppTheme.webFonts = false;
  AppTheme.liveEffects = false;
  await testMain();
}
