import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/device_location_service.dart';
import '../domain/location_service.dart';

final gymRepositoryProvider = Provider<GymRepository>(
  (ref) => throw UnimplementedError('gymRepositoryProvider'),
);
final locationServiceProvider = Provider<LocationService>(
  (ref) => DeviceLocationService(),
);

/// True only when a Maps key was supplied to the native build.
final mapsEnabledProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('MAPS_ENABLED'),
);
final openLinkProvider = Provider<Future<void> Function(Uri)>(
  (ref) => (uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  },
);

final filterProvider = NotifierProvider<FilterState, GymFilter>(
  FilterState.new,
);

class FilterState extends Notifier<GymFilter> {
  @override
  GymFilter build() => const GymFilter();
  void set(GymFilter filter) => state = filter;
}

final searchResultsProvider = FutureProvider<List<Gym>>(
  (ref) => ref.watch(gymRepositoryProvider).search(ref.watch(filterProvider)),
);

final gymDetailProvider = FutureProvider.autoDispose.family<GymDetail, String>(
  (ref, id) => ref.watch(gymRepositoryProvider).detail(id),
);

final favouriteIdsProvider = FutureProvider<Set<String>>((ref) {
  // Reload when a different member signs in.
  ref.watch(userProvider);
  return ref.watch(gymRepositoryProvider).favouriteIds();
});

final savedGymsProvider = FutureProvider<List<Gym>>((ref) {
  ref.watch(favouriteIdsProvider);
  return ref.watch(gymRepositoryProvider).favourites();
});
