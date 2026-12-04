import 'dart:typed_data';

import 'package:domain_models/domain_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'failures.dart';

Map<String, dynamic> searchBody(GymFilter f) => {
  if (f.query.trim().isNotEmpty) 'query': f.query.trim(),
  if (f.emirate != null) 'emirate': _emirate(f.emirate!),
  if (f.tier != null) 'tier': f.tier!.name,
  if (f.amenities.isNotEmpty) 'amenities': f.amenities.toList(),
  if (f.openNow) 'open_now': true,
  if (f.womenOnly) 'women_only': true,
  if (f.lat != null) 'lat': f.lat,
  if (f.lng != null) 'lng': f.lng,
  if (f.radiusM != null) 'radius_m': f.radiusM,
};

String _emirate(Emirate e) =>
    e.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

List<Gym> _gyms(Object? rows) => [
  for (final row in rows! as List) Gym.fromJson(row as Map<String, dynamic>),
];

class SupabaseGymRepository implements GymRepository {
  SupabaseGymRepository(this._client);

  final SupabaseClient _client;

  Future<List<Gym>> _search(Map<String, dynamic> body) async =>
      _gyms((await _client.functions.invoke('search_gyms', body: body)).data);

  @override
  Future<List<Gym>> search(GymFilter filter) =>
      guard(() => _search(searchBody(filter)));

  @override
  Future<GymDetail> detail(String id) => guard(() async {
    final found = await _search({
      'ids': [id],
    });
    final hours = await _client
        .from('gym_hours')
        .select()
        .eq('gym_id', id)
        .order('weekday');
    final rules = await _client.from('gym_rules').select().eq('gym_id', id);
    final photos = await _client
        .from('gym_photos')
        .select('path')
        .eq('gym_id', id)
        .order('position');
    return GymDetail(
      gym: found.single,
      hours: [for (final h in hours) GymHours.fromJson(h)],
      rules: [for (final r in rules) GymRule.fromJson(r)],
      photoUrls: [
        for (final p in photos)
          _client.storage.from('gym-photos').getPublicUrl(p['path'] as String),
      ],
    );
  });

  @override
  Future<Set<String>> favouriteIds() => guard(() async {
    final rows = await _client.from('favourites').select('gym_id');
    return {for (final row in rows) row['gym_id'] as String};
  });

  @override
  Future<List<Gym>> favourites() => guard(() async {
    final ids = await favouriteIds();
    return ids.isEmpty ? <Gym>[] : await _search({'ids': ids.toList()});
  });

  @override
  Future<void> setFavourite(String id, bool saved) => guard(() async {
    final userId = _client.auth.currentUser!.id;
    if (saved) {
      await _client.from('favourites').upsert({
        'user_id': userId,
        'gym_id': id,
      });
    } else {
      await _client
          .from('favourites')
          .delete()
          .eq('user_id', userId)
          .eq('gym_id', id);
    }
  });
}

class SupabaseAdminGymRepository implements AdminGymRepository {
  SupabaseAdminGymRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Gym>> list() =>
      guard(() async => _gyms(await _client.rpc('admin_list_gyms')));

  @override
  Future<String> save(Gym gym) => guard(() async {
    final json = gym.toJson();
    if (gym.id.isEmpty) json.remove('id');
    return await _client.rpc('admin_save_gym', params: {'p': json}) as String;
  });

  @override
  Future<void> setStatus(String id, GymStatus status) => guard(
    () => _client.from('gyms').update({'status': status.name}).eq('id', id),
  );

  @override
  Future<List<GymHours>> hours(String id) => guard(() async {
    final rows = await _client
        .from('gym_hours')
        .select()
        .eq('gym_id', id)
        .order('weekday');
    return [for (final row in rows) GymHours.fromJson(row)];
  });

  @override
  Future<void> setHours(String id, List<GymHours> hours) => guard(
    () => _client.rpc(
      'admin_set_gym_hours',
      params: {
        'p_gym': id,
        'p_hours': [for (final h in hours) h.toJson()],
      },
    ),
  );

  @override
  Future<void> addPhoto(
    String gymId,
    List<int> bytes,
    String extension,
  ) => guard(() async {
    final path = '$gymId/${DateTime.now().millisecondsSinceEpoch}.$extension';
    await _client.storage
        .from('gym-photos')
        .uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: FileOptions(
            contentType: extension == 'png' ? 'image/png' : 'image/jpeg',
          ),
        );
    await _client.from('gym_photos').insert({'gym_id': gymId, 'path': path});
  });
}
