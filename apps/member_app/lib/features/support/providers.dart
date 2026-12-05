import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => throw UnimplementedError('supportRepositoryProvider'),
);

final ticketsProvider = FutureProvider.autoDispose<List<Ticket>>((ref) {
  ref.watch(userProvider);
  return ref.watch(supportRepositoryProvider).tickets();
});
