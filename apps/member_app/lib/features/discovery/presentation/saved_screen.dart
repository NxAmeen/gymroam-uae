import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'gym_tile.dart';
import 'providers.dart';

/// The Trips tab shows saved gyms until the trip planner exists.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabTrips)),
      body: ResponsiveBody(
        child: ref
            .watch(savedGymsProvider)
            .when(
              loading: () => const StateView.loading(),
              error: (error, _) => StateView.error(
                error,
                onRetry: () => ref.invalidate(favouriteIdsProvider),
              ),
              data: (gyms) => gyms.isEmpty
                  ? StateView.empty(
                      message: l.tripsEmpty,
                      icon: Icons.favorite_border,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 80),
                      children: [for (final gym in gyms) GymTile(gym)],
                    ),
            ),
      ),
    );
  }
}
