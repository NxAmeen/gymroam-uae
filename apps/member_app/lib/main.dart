import 'package:auth_feature/auth_feature.dart';

import 'package:supabase_client/supabase_client.dart';

import 'app.dart';
import 'features/billing/providers.dart';
import 'features/checkin/providers.dart';
import 'features/discovery/presentation/providers.dart';
import 'features/support/providers.dart';

Future<void> main() => runGymRoamApp(
  app: const MemberApp(),
  redirectUrl: 'ae.gymroam.member://login-callback',
  overrides: (client) => [
    billingRepositoryProvider.overrideWithValue(
      SupabaseBillingRepository(client),
    ),
    checkinRepositoryProvider.overrideWithValue(
      SupabaseCheckinRepository(client),
    ),
    supportRepositoryProvider.overrideWithValue(
      SupabaseSupportRepository(client),
    ),
    gymRepositoryProvider.overrideWithValue(SupabaseGymRepository(client)),
  ],
);
