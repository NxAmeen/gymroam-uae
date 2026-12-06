import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/ticket_form.dart';
import 'providers.dart';

Uri directionsUri(Gym gym, TargetPlatform platform) =>
    platform == TargetPlatform.iOS
    ? Uri.https('maps.apple.com', '/', {'daddr': '${gym.lat},${gym.lng}'})
    : Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': '${gym.lat},${gym.lng}',
      });

class GymDetailScreen extends ConsumerWidget {
  const GymDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(gymDetailProvider(id));
    return Scaffold(
      appBar: AppBar(actions: [_FavouriteButton(id)]),
      body: ResponsiveBody(
        child: detail.when(
          loading: () => const StateView.loading(),
          error: (error, _) => StateView.error(
            error,
            onRetry: () => ref.invalidate(gymDetailProvider(id)),
          ),
          data: (d) => _body(context, ref, d),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, GymDetail detail) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final scheme = theme.colorScheme;
    final gym = detail.gym;
    // 5 January 2026 was a Monday.
    String day(int? weekday) => weekday == null
        ? l.everyDay
        : MaterialLocalizations.of(context)
              .formatMediumDate(DateTime(2026, 1, 4 + weekday))
              .split(l.localeName == 'ar' ? '،' : ',')
              .first;
    String short(String time) => time.substring(0, 5);
    String span(String opens, String closes) => opens == closes
        ? l.allDay
        : '\u2066${short(opens)} - ${short(closes)}\u2069';
    String rule(GymRule r) => [
      switch (r.kind) {
        'women_only' => l.ruleWomen,
        'men_only' => l.ruleMen,
        'blackout' => l.ruleBlackout,
        _ => l.ruleCapacity,
      },
      if (r.kind != 'capacity') day(r.weekday),
      if (r.starts != null && r.ends != null) span(r.starts!, r.ends!),
    ].join(' · ');
    final today = DateTime.now().weekday;
    final open = gym.openNow;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Reveal(
          child: detail.photoUrls.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.lg),
                  child: SizedBox(
                    height: 220,
                    child: PageView(
                      children: [
                        for (final url in detail.photoUrls)
                          Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Center(
                              child: Icon(LucideIcons.imageOff),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              : GymCover(
                  tier: gym.tier,
                  height: 190,
                  alignment: AlignmentDirectional.bottomStart,
                  borderRadius: BorderRadius.circular(Radii.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gymName(l, gym),
                        style: text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${gym.area}, ${emirateName(l, gym.emirate)}',
                        style: text.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        if (detail.photoUrls.isNotEmpty) ...[
          const SizedBox(height: Gap.md),
          Text(gymName(l, gym), style: text.headlineSmall),
          Text(
            '${gym.area}, ${emirateName(l, gym.emirate)}',
            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: Gap.md),
        Reveal(
          index: 1,
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: _Fact(
                  icon: LucideIcons.clock,
                  value: open ? l.open : l.closed,
                  colour: open
                      ? AppColors.open(theme.brightness)
                      : AppColors.closed(theme.brightness),
                ),
              ),
              Expanded(
                child: _Fact(
                  icon: LucideIcons.ticket,
                  value: gym.visitCost == 1 ? l.oneVisit : l.twoVisits,
                  colour: scheme.primary,
                ),
              ),
              Expanded(
                child: _Fact(
                  icon: gym.tier == GymTier.premium
                      ? LucideIcons.crown
                      : LucideIcons.dumbbell,
                  value: tierName(l, gym.tier),
                  colour: gym.tier == GymTier.premium
                      ? AppColors.gold(theme.brightness)
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        Reveal(
          index: 2,
          child: FilledButton.icon(
            icon: const Icon(LucideIcons.navigation, size: 20),
            label: Text(l.directions),
            onPressed: () => ref.read(openLinkProvider)(
              directionsUri(gym, defaultTargetPlatform),
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(LucideIcons.flag, size: 18),
            label: Text(l.reportRefused),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TicketForm(gymId: gym.id),
              ),
            ),
          ),
        ),
        if (gym.amenities.isNotEmpty) ...[
          const SizedBox(height: Gap.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final code in gym.amenities)
                Chip(
                  avatar: Icon(amenityIcon(code), size: 18),
                  label: Text(amenityName(l, code)),
                ),
            ],
          ),
        ],
        SectionTitle(l.hours),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                for (final h in detail.hours)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            day(h.weekday),
                            style: text.bodyLarge?.copyWith(
                              fontWeight: h.weekday == today
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: h.weekday == today ? scheme.primary : null,
                            ),
                          ),
                        ),
                        Text(
                          span(h.opens, h.closes),
                          style: text.bodyLarge?.copyWith(
                            fontWeight: h.weekday == today
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (gym.womenOnly || detail.rules.isNotEmpty) ...[
          SectionTitle(l.rules),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  if (gym.womenOnly)
                    _Rule(LucideIcons.users, l.ruleWomenGym),
                  for (final r in detail.rules)
                    _Rule(LucideIcons.shieldCheck, rule(r)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One short fact about the gym: an icon and a word or two.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.value, required this.colour});

  final IconData icon;
  final String value;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Column(
          spacing: 8,
          children: [
            IconBadge(icon, size: 40, colour: colour),
            Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      ),
      Expanded(
        child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
      ),
    ],
  );
}

class _FavouriteButton extends ConsumerWidget {
  const _FavouriteButton(this.id);

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final saved = ref.watch(favouriteIdsProvider).value?.contains(id);
    return IconButton(
      key: const Key('favourite'),
      tooltip: saved == true ? l.removeGym : l.saveGym,
      icon: saved == true
          ? Icon(Icons.favorite, color: Theme.of(context).colorScheme.primary)
          : const Icon(LucideIcons.heart),
      onPressed: saved == null
          ? null
          : () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await ref.read(gymRepositoryProvider).setFavourite(id, !saved);
                ref.invalidate(favouriteIdsProvider);
              } catch (error) {
                messenger.showSnackBar(
                  SnackBar(content: Text(failureText(l, error))),
                );
              }
            },
    );
  }
}
