import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

class Session {
  const Session.signedOut()
    : user = null,
      profile = null,
      consentsAccepted = false;

  const Session({
    required AuthUser this.user,
    required Profile this.profile,
    required this.consentsAccepted,
  });

  final AuthUser? user;
  final Profile? profile;
  final bool consentsAccepted;
}

final userProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

final sessionProvider = FutureProvider<Session>((ref) async {
  final user = await ref.watch(userProvider.future);
  if (user == null) return const Session.signedOut();
  final profiles = ref.watch(profileRepositoryProvider);
  final profile = await profiles.load(user.id);
  return Session(
    user: user,
    profile: profile,
    consentsAccepted: await profiles.hasCurrentConsents(),
  );
});
