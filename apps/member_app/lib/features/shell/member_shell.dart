import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

/// Five tabs with check-in as a raised centre button, one tap from anywhere.
class MemberShell extends StatelessWidget {
  const MemberShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _checkIn = 2;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    void go(int index) =>
        shell.goBranch(index, initialLocation: index == shell.currentIndex);
    NavigationDestination item(Widget icon, String label) =>
        NavigationDestination(icon: icon, label: label);

    return Scaffold(
      body: shell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton.large(
        key: const Key('checkInButton'),
        tooltip: l.tabCheckIn,
        shape: const CircleBorder(),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        onPressed: () => go(_checkIn),
        child: const Icon(Icons.qr_code_2, size: 44),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: go,
        destinations: [
          item(const Icon(Icons.home_outlined), l.tabHome),
          item(const Icon(Icons.explore_outlined), l.tabExplore),
          // Sits under the raised button.
          item(const SizedBox(height: 24), l.tabCheckIn),
          item(const Icon(Icons.map_outlined), l.tabTrips),
          item(const Icon(Icons.person_outline), l.tabProfile),
        ],
      ),
    );
  }
}
