import 'package:auth_feature/auth_feature.dart';
import 'package:supabase_client/supabase_client.dart';

import 'app.dart';
import 'features/gyms/providers.dart';
import 'features/portal/common.dart';

Future<void> main() => runGymRoamApp(
  app: const PortalApp(),
  redirectUrl: Uri.base.origin,
  overrides: (client) => [
    portalRepositoryProvider.overrideWithValue(
      SupabasePortalRepository(client),
    ),
    adminGymRepositoryProvider.overrideWithValue(
      SupabaseAdminGymRepository(client),
    ),
  ],
);
