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
    // A soft glow in the brand colour lifts the button off the bar.
    final checkIn = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.4),
            blurRadius: 22,
            spreadRadius: 1,
          ),
        ],
      ),
      child: FloatingActionButton.large(
        key: const Key('checkInButton'),
        tooltip: l.tabCheckIn,
        elevation: 0,
        shape: const CircleBorder(),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        onPressed: () => go(_checkIn),
        child: const Icon(LucideIcons.qrCode, size: 40),
      ),
    );
    final rail = useSideRail(MediaQuery.sizeOf(context));
    final tabs = [
      (const Icon(LucideIcons.house), l.tabHome),
      (const Icon(LucideIcons.compass), l.tabExplore),
      // Sits under, or beside, the large button.
      (const SizedBox(height: 24, width: 24), l.tabCheckIn),
      (const Icon(LucideIcons.mapPin), l.tabTrips),
      (const Icon(LucideIcons.user), l.tabProfile),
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
                              LucideIcons.qrCode,
                              size: 32,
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
