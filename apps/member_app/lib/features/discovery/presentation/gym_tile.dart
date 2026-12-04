import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

String distanceText(AppLocalizations l, double metres) =>
    l.distanceKm((metres / 1000).toStringAsFixed(1));

class GymTile extends StatelessWidget {
  const GymTile(this.gym, {super.key});

  final Gym gym;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        minVerticalPadding: 12,
        title: Text(gymName(l, gym)),
        subtitle: Text(
          [
            '${gym.area}, ${emirateName(l, gym.emirate)}',
            [
              gym.openNow ? l.open : l.closed,
              gym.visitCost == 1 ? l.oneVisit : l.twoVisits,
              if (gym.womenOnly) l.ruleWomenGym,
              if (gym.distanceM != null) distanceText(l, gym.distanceM!),
            ].join(' · '),
          ].join('\n'),
        ),
        onTap: () => context.push('/gym/${gym.id}'),
      ),
    );
  }
}
