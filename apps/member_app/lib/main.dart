import 'package:auth_feature/auth_feature.dart';

import 'package:supabase_client/supabase_client.dart';

import 'app.dart';
import 'features/discovery/presentation/providers.dart';

Future<void> main() => runGymRoamApp(
  app: const MemberApp(),
  redirectUrl: 'ae.gymroam.member://login-callback',
  overrides: (client) => [
    gymRepositoryProvider.overrideWithValue(SupabaseGymRepository(client)),
  ],
);
