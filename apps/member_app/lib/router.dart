import 'package:auth_feature/auth_feature.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'features/auth/domain/redirect.dart';
import 'features/auth/presentation/splash_screen.dart';
import 'features/discovery/presentation/explore_screen.dart';
import 'features/discovery/presentation/gym_detail_screen.dart';
import 'features/discovery/presentation/saved_screen.dart';
import 'features/profile/presentation/profile_form.dart';
import 'features/profile/presentation/profile_tab.dart';
import 'features/profile/presentation/waiver_screen.dart';
import 'features/shell/member_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);

  StatefulShellBranch branch(String path, WidgetBuilder build) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: (context, _) => build(context))],
      );

  StatefulShellBranch placeholder(
    String path,
    String Function(AppLocalizations) title,
    String Function(AppLocalizations) message,
  ) => branch(path, (context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title(l))),
      body: StateView.empty(message: message(l)),
    );
  });

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (_, state) {
      final session = ref.read(sessionProvider);
      if (session.hasError && !session.isLoading) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }
      return redirectFor(session.value, state.matchedLocation);
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: '/sign-in',
        builder: (context, _) =>
            SignInScreen(onPhone: () => context.go('/phone')),
      ),
      GoRoute(
        path: '/phone',
        builder: (context, _) => PhoneScreen(
          onBack: ref.read(sessionProvider).value?.user == null
              ? () => context.go('/sign-in')
              : null,
        ),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (_, _) => const ProfileSetupScreen(),
      ),
      GoRoute(path: '/waiver', builder: (_, _) => const WaiverScreen()),
      GoRoute(
        path: '/gym/:id',
        builder: (_, state) => GymDetailScreen(id: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MemberShell(shell: shell),
        branches: [
          placeholder('/home', (l) => l.tabHome, (l) => l.homeEmpty),
          branch('/explore', (_) => const ExploreScreen()),
          placeholder('/check-in', (l) => l.tabCheckIn, (l) => l.checkInEmpty),
          branch('/trips', (_) => const SavedScreen()),
          branch('/profile', (_) => const ProfileTab()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  ref.onDispose(refresh.dispose);
  return router;
});
