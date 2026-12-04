import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminGymRepositoryProvider = Provider<AdminGymRepository>(
  (ref) => throw UnimplementedError('adminGymRepositoryProvider'),
);

final adminGymsProvider = FutureProvider.autoDispose<List<Gym>>(
  (ref) => ref.watch(adminGymRepositoryProvider).list(),
);
