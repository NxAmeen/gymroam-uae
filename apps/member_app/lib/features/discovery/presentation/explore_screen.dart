import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/location_service.dart';
import 'filter_sheet.dart';
import 'gym_tile.dart';
import 'map_view.dart';
import 'providers.dart';

const nearbyRadiusM = 25000;

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreState();
}

class _ExploreState extends ConsumerState<ExploreScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  bool _map = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  GymFilter get _filter => ref.read(filterProvider);
  void _set(GymFilter filter) => ref.read(filterProvider.notifier).set(filter);

  Future<void> _toggleNearMe(bool on) async {
    if (!on) {
      _set(_filter.copyWith(lat: null, lng: null, radiusM: null));
      return;
    }
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final at = await ref.read(locationServiceProvider).current();
      if (!mounted) return;
      _set(_filter.copyWith(lat: at.lat, lng: at.lng, radiusM: nearbyRadiusM));
    } on LocationUnavailable {
      messenger.showSnackBar(SnackBar(content: Text(l.locationDenied)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(filterProvider);
    final results = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabExplore),
        actions: [
          IconButton(
            tooltip: _map ? l.listView : l.mapView,
            icon: Icon(_map ? LucideIcons.layoutList : LucideIcons.map),
            onPressed: () => setState(() => _map = !_map),
          ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: _map ? double.infinity : 840,
        child: Column(
          children: [
            // Large text on a short screen: the search and filters scroll
            // rather than squeeze out the results.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.4,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        key: const Key('search'),
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l.searchHint,
                          prefixIcon: const Icon(LucideIcons.search, size: 20),
                        ),
                        onChanged: (text) {
                          _debounce?.cancel();
                          _debounce = Timer(
                            const Duration(milliseconds: 400),
                            () => _set(_filter.copyWith(query: text)),
                          );
                        },
                      ),
                    ),
                    // Wraps, so every filter stays in view on a narrow phone.
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          ActionChip(
                            avatar: const Icon(
                              LucideIcons.slidersHorizontal,
                              size: 16,
                            ),
                            label: Text(l.filters),
                            onPressed: () async {
                              final next = await showFilterSheet(
                                context,
                                _filter,
                              );
                              if (next != null) _set(next);
                            },
                          ),
                          FilterChip(
                            avatar: const Icon(LucideIcons.locateFixed, size: 16),
                            label: Text(l.nearMe),
                            selected: filter.lat != null,
                            onSelected: _toggleNearMe,
                          ),
                          FilterChip(
                            avatar: const Icon(LucideIcons.clock, size: 16),
                            label: Text(l.openNow),
                            selected: filter.openNow,
                            onSelected: (v) =>
                                _set(_filter.copyWith(openNow: v)),
                          ),
                          FilterChip(
                            avatar: const Icon(LucideIcons.users, size: 16),
                            label: Text(l.womenOnly),
                            selected: filter.womenOnly,
                            onSelected: (v) =>
                                _set(_filter.copyWith(womenOnly: v)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: results.when(
                skipLoadingOnRefresh: false,
                skipLoadingOnReload: false,
                loading: () => const SkeletonList(),
                error: (error, _) => StateView.error(
                  error,
                  onRetry: () => ref.invalidate(searchResultsProvider),
                ),
                data: (gyms) => _results(l, filter, gyms),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _results(AppLocalizations l, GymFilter filter, List<Gym> gyms) {
    if (_map) {
      return GymMap(
        gyms: gyms,
        centre: filter.lat == null ? null : LatLng(filter.lat!, filter.lng!),
      );
    }
    if (gyms.isEmpty) {
      final nearby = filter.radiusM != null;
      return Column(
        children: [
          Expanded(
            child: StateView.empty(
              message: nearby ? l.noGymsNearby : l.noGymsMatch,
              icon: LucideIcons.searchX,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 48),
            child: FilledButton(
              onPressed: () {
                if (nearby) {
                  final wider = filter.radiusM! * 4;
                  _set(filter.copyWith(radiusM: wider > 400000 ? null : wider));
                } else {
                  _search.clear();
                  _set(const GymFilter());
                }
              },
              child: Text(nearby ? l.widerRadius : l.clearFilters),
            ),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: gyms.length,
      itemBuilder: (_, i) => GymTile(gyms[i], index: i),
    );
  }
}
