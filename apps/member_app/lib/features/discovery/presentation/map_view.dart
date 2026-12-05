import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

/// OpenStreetMap tiles: free, no key, no billing account. Their usage policy
/// asks for attribution, shown below the map.
const _tiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _appId = 'ae.gymroam.member_app';

class GymMap extends StatelessWidget {
  const GymMap({super.key, required this.gyms, this.centre});

  final List<Gym> gyms;
  final LatLng? centre;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter:
                centre ??
                (gyms.isEmpty
                    ? const LatLng(24.9, 55.0)
                    : LatLng(gyms.first.lat, gyms.first.lng)),
            initialZoom: centre == null ? 8 : 12,
          ),
          children: [
            TileLayer(urlTemplate: _tiles, userAgentPackageName: _appId),
            MarkerLayer(
              markers: [
                for (final gym in gyms)
                  Marker(
                    point: LatLng(gym.lat, gym.lng),
                    width: 48,
                    height: 48,
                    child: Semantics(
                      button: true,
                      label: gymName(l, gym),
                      child: Tooltip(
                        message: gymName(l, gym),
                        child: IconButton(
                          // Full-size target, so it meets the 48 px rule.
                          constraints: const BoxConstraints.tightFor(
                            width: 48,
                            height: 48,
                          ),
                          icon: Icon(
                            Icons.location_on,
                            size: 40,
                            color: colors.primary,
                          ),
                          onPressed: () => context.push('/gym/${gym.id}'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          left: 8,
          bottom: 4,
          child: ColoredBox(
            color: colors.surface.withValues(alpha: 0.8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                l.mapAttribution,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
