import 'package:auth_feature/auth_feature.dart';

import 'app.dart';

Future<void> main() =>
    runGymRoamApp(app: const PortalApp(), redirectUrl: Uri.base.origin);
