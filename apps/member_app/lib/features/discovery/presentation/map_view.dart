import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

class GymMap extends StatelessWidget {
  const GymMap({super.key, required this.gyms, this.centre});

  final List<Gym> gyms;
  final LatLng? centre;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target:
            centre ??
            (gyms.isEmpty
                ? const LatLng(24.9, 55.0)
                : LatLng(gyms.first.lat, gyms.first.lng)),
        zoom: centre == null ? 8 : 12,
      ),
      markers: {
        for (final gym in gyms)
          Marker(
            markerId: MarkerId(gym.id),
            position: LatLng(gym.lat, gym.lng),
            infoWindow: InfoWindow(
              title: gymName(l, gym),
              onTap: () => context.push('/gym/${gym.id}'),
            ),
          ),
      },
    );
  }
}
