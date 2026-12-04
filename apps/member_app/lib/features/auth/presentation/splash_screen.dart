import 'package:auth_feature/auth_feature.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      body: session.hasError && !session.isLoading
          ? StateView.error(
              session.error!,
              onRetry: () {
                ref.invalidate(userProvider);
                ref.invalidate(sessionProvider);
              },
            )
          : const StateView.loading(),
    );
  }
}
