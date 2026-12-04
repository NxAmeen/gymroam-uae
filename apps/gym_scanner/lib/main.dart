import 'package:auth_feature/auth_feature.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() => runGymRoamApp(
  app: const ScannerApp(),
  redirectUrl: 'ae.gymroam.scanner://login-callback',
);

final _router = Provider<GoRouter>(
  (ref) => GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => RoleGate(
          allowed: const {UserRole.gymStaff, UserRole.gymManager},
          builder: (_) => const _Reception(),
        ),
      ),
    ],
  ),
);

class ScannerApp extends ConsumerWidget {
  const ScannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: ref.watch(themeModeProvider),
    localizationsDelegates: localizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: ref.watch(_router),
  );
}

class _Reception extends StatelessWidget {
  const _Reception();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.scannerTitle),
        actions: const [SignOutButton()],
      ),
      body: StateView.empty(
        message: l.scannerEmpty,
        icon: Icons.qr_code_scanner,
      ),
    );
  }
}
