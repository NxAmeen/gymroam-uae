import 'package:auth_feature/auth_feature.dart';

const _gates = {'/splash', '/sign-in', '/phone', '/profile-setup', '/waiver'};

/// Where the member must be. A null session means loading or failed.
String? redirectFor(Session? session, String location) {
  String? to(String target) => location == target ? null : target;

  if (session == null) return to('/splash');
  final user = session.user;
  if (user == null) return location == '/phone' ? null : to('/sign-in');
  if (!user.phoneVerified) return to('/phone');
  if (!session.profile!.isComplete) return to('/profile-setup');
  if (!session.consentsAccepted) return to('/waiver');
  return _gates.contains(location) ? '/home' : null;
}
