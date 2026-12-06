import 'package:auth_feature/auth_feature.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_client/supabase_client.dart';

import 'app.dart';
import 'features/billing/providers.dart';
import 'features/checkin/providers.dart';
import 'features/discovery/presentation/providers.dart';
import 'features/support/providers.dart';

Future<void> main() => runGymRoamApp(
  app: const MemberApp(),
  // A browser cannot follow the phone's custom link, so on the web (testing
  // only) sign-in returns to the page itself.
  redirectUrl: kIsWeb ? Uri.base.origin : 'ae.gymroam.member://login-callback',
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
