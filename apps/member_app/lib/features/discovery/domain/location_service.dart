class LocationUnavailable implements Exception {}

abstract interface class LocationService {
  /// Asks for permission if needed. Throws LocationUnavailable.
  Future<({double lat, double lng})> current();
}
