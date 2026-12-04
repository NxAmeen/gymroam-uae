import 'package:auth_feature/auth_feature.dart';
import 'package:supabase_client/supabase_client.dart';

import 'app.dart';
import 'features/gyms/providers.dart';

Future<void> main() => runGymRoamApp(
  app: const PortalApp(),
  redirectUrl: Uri.base.origin,
  overrides: (client) => [
    adminGymRepositoryProvider.overrideWithValue(
      SupabaseAdminGymRepository(client),
    ),
  ],
);
