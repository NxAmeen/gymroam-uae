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
    final text = Theme.of(context).textTheme;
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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (detail.photoUrls.isNotEmpty)
          SizedBox(
            height: 200,
            child: PageView(
              children: [
                for (final url in detail.photoUrls)
                  Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image_outlined),
                  ),
              ],
            ),
          ),
        Text(gymName(l, gym), style: text.headlineSmall),
        Text('${gym.area}, ${emirateName(l, gym.emirate)}'),
        Text(
          [
            gym.openNow ? l.open : l.closed,
            tierName(l, gym.tier),
            gym.visitCost == 1 ? l.oneVisit : l.twoVisits,
          ].join(' · '),
          style: text.titleMedium,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          icon: const Icon(Icons.directions),
          label: Text(l.directions),
          onPressed: () => ref.read(openLinkProvider)(
            directionsUri(gym, defaultTargetPlatform),
          ),
        ),
        TextButton.icon(
          icon: const Icon(Icons.report_outlined),
          label: Text(l.reportRefused),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => TicketForm(gymId: gym.id)),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final code in gym.amenities)
              Chip(label: Text(amenityName(l, code))),
          ],
        ),
        const SizedBox(height: 16),
        Text(l.hours, style: text.titleMedium),
        for (final h in detail.hours)
          Text('${day(h.weekday)}: ${span(h.opens, h.closes)}'),
        if (gym.womenOnly || detail.rules.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l.rules, style: text.titleMedium),
          if (gym.womenOnly) Text(l.ruleWomenGym),
          for (final r in detail.rules) Text(rule(r)),
        ],
      ],
    );
  }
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
      icon: Icon(saved == true ? Icons.favorite : Icons.favorite_border),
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
