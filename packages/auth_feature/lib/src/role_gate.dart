import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';
import 'session.dart';
import 'sign_in_screens.dart';

/// Staff and admin apps: email sign-in, then only the allowed roles.
/// The database enforces the same rules; this only chooses the screen.
class RoleGate extends ConsumerWidget {
  const RoleGate({super.key, required this.allowed, required this.builder});

  final Set<UserRole> allowed;
  final Widget Function(UserRole role) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session.hasError && !session.isLoading) {
      return Scaffold(
        body: StateView.error(
          session.error!,
          onRetry: () {
            ref.invalidate(userProvider);
            ref.invalidate(sessionProvider);
          },
        ),
      );
    }
    final value = session.value;
    if (value == null) return const Scaffold(body: StateView.loading());
    if (value.user == null) {
      return const SignInScreen(allowSignUp: false, showSocial: false);
    }
    final role = value.profile!.role;
    if (allowed.contains(role)) return builder(role);

    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.noAccessTitle),
        actions: const [SignOutButton()],
      ),
      body: StateView.empty(message: l.noAccessBody, icon: Icons.lock_outline),
    );
  }
}

class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: AppLocalizations.of(context).signOut,
    icon: const Icon(Icons.logout),
    onPressed: () => ref.read(authRepositoryProvider).signOut(),
  );
}
