import 'package:auth_feature/auth_feature.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'features/portal/admin.dart';
import 'features/portal/manager.dart';

/// The area each role lands in.
const areas = {
  UserRole.platformAdmin: '/admin',
  UserRole.gymManager: '/manager',
  UserRole.companyAdmin: '/company',
};

final routerProvider = Provider<GoRouter>((ref) {
  GoRoute area(UserRole role, String Function(AppLocalizations) title) =>
      GoRoute(
        path: areas[role]!,
        // Each area admits only its own role.
        builder: (context, _) => RoleGate(
          allowed: {role},
          builder: (_) {
            if (role == UserRole.platformAdmin) return const AdminScreen();
            if (role == UserRole.gymManager) return const ManagerScreen();
            final l = AppLocalizations.of(context);
            return Scaffold(
              appBar: AppBar(
                title: Text(title(l)),
                actions: const [SignOutButton()],
              ),
              body: StateView.empty(message: l.portalEmpty),
            );
          },
        ),
      );

  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => RoleGate(
          allowed: areas.keys.toSet(),
          builder: (role) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.go(areas[role]!);
            });
            return const Scaffold(body: StateView.loading());
          },
        ),
      ),
      area(UserRole.platformAdmin, (l) => l.portalAdmin),
      area(UserRole.gymManager, (l) => l.portalManager),
      area(UserRole.companyAdmin, (l) => l.portalCompany),
    ],
  );
});

class PortalApp extends ConsumerWidget {
  const PortalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: ref.watch(themeModeProvider),
    localizationsDelegates: localizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: ref.watch(routerProvider),
  );
}
