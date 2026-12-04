import 'package:auth_feature/auth_feature.dart';

import 'app.dart';

Future<void> main() => runGymRoamApp(
  app: const MemberApp(),
  redirectUrl: 'ae.gymroam.member://login-callback',
);
