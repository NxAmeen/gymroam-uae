import 'package:design_system/design_system.dart';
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
    final checkIn = FloatingActionButton.large(
      key: const Key('checkInButton'),
      tooltip: l.tabCheckIn,
      shape: const CircleBorder(),
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      onPressed: () => go(_checkIn),
      child: const Icon(Icons.qr_code_2, size: 44),
    );
    final rail = useSideRail(MediaQuery.sizeOf(context));
    final tabs = [
      (const Icon(Icons.home_outlined), l.tabHome),
      (const Icon(Icons.explore_outlined), l.tabExplore),
      // Sits under, or beside, the large button.
      (const SizedBox(height: 24, width: 24), l.tabCheckIn),
      (const Icon(Icons.map_outlined), l.tabTrips),
      (const Icon(Icons.person_outline), l.tabProfile),
    ];

    return Scaffold(
      body: Row(
        children: [
          if (rail)
            SafeArea(
              child: NavigationRail(
                scrollable: true,
                labelType: NavigationRailLabelType.all,
                selectedIndex: shell.currentIndex,
                onDestinationSelected: go,
                destinations: [
                  for (final (i, (icon, label)) in tabs.indexed)
                    NavigationRailDestination(
                      icon: i == _checkIn
                          ? Icon(
                              Icons.qr_code_2,
                              size: 36,
                              color: colors.primary,
                            )
                          : icon,
                      label: Text(label),
                    ),
                ],
              ),
            ),
          // Keyed so the open tab keeps its state when the screen rotates.
          Expanded(key: const ValueKey('tab'), child: shell),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: rail ? null : checkIn,
      bottomNavigationBar: rail
          ? null
          : NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: go,
              destinations: [
                for (final (icon, label) in tabs)
                  NavigationDestination(icon: icon, label: label),
              ],
            ),
    );
  }
}
