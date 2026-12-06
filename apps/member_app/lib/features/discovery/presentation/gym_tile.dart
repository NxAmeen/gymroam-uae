import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

String distanceText(AppLocalizations l, double metres) =>
    l.distanceKm((metres / 1000).toStringAsFixed(1));

/// A gym as a card: a cover with its status, then the name, place and perks.
class GymTile extends StatelessWidget {
  const GymTile(this.gym, {super.key, this.index = 0});

  final Gym gym;

  /// Position in the list, so the cards appear one after another.
  final int index;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final open = gym.openNow;
    return Reveal(
      index: index,
      child: Card(
        child: InkWell(
          onTap: () => context.push('/gym/${gym.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GymCover(
                tier: gym.tier,
                height: 104,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Pill(
                        open ? l.open : l.closed,
                        icon: LucideIcons.clock,
                        onCover: true,
                      ),
                      if (gym.tier == GymTier.premium)
                        Pill(
                          tierName(l, gym.tier),
                          icon: LucideIcons.crown,
                          onCover: true,
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(
                      gymName(l, gym),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      spacing: 6,
                      children: [
                        Icon(
                          LucideIcons.mapPin,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        Expanded(
                          child: Text(
                            '${gym.area}, ${emirateName(l, gym.emirate)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Pill(
                            gym.visitCost == 1 ? l.oneVisit : l.twoVisits,
                            icon: LucideIcons.ticket,
                            colour: theme.colorScheme.primary,
                          ),
                          if (gym.womenOnly)
                            Pill(
                              l.ruleWomenGym,
                              icon: LucideIcons.users,
                              colour: AppColors.gold(brightness),
                            ),
                          if (gym.distanceM != null)
                            Pill(
                              distanceText(l, gym.distanceM!),
                              icon: LucideIcons.navigation,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
