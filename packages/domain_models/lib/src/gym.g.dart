// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gym.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Gym _$GymFromJson(Map<String, dynamic> json) => _Gym(
  id: json['id'] as String,
  nameEn: json['name_en'] as String,
  nameAr: json['name_ar'] as String,
  emirate: $enumDecode(_$EmirateEnumMap, json['emirate']),
  city: json['city'] as String,
  area: json['area'] as String,
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
  tier: $enumDecodeNullable(_$GymTierEnumMap, json['tier']) ?? GymTier.standard,
  visitCost: (json['visit_cost'] as num?)?.toInt() ?? 1,
  womenOnly: json['women_only'] as bool? ?? false,
  amenities:
      (json['amenities'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  distanceM: (json['distance_m'] as num?)?.toDouble(),
  openNow: json['open_now'] as bool? ?? false,
  photoPath: json['photo_path'] as String?,
  payoutFils: (json['payout_fils'] as num?)?.toInt(),
  status: $enumDecodeNullable(_$GymStatusEnumMap, json['status']),
);

Map<String, dynamic> _$GymToJson(_Gym instance) => <String, dynamic>{
  'id': instance.id,
  'name_en': instance.nameEn,
  'name_ar': instance.nameAr,
  'emirate': _$EmirateEnumMap[instance.emirate]!,
  'city': instance.city,
  'area': instance.area,
  'lat': instance.lat,
  'lng': instance.lng,
  'tier': _$GymTierEnumMap[instance.tier]!,
  'visit_cost': instance.visitCost,
  'women_only': instance.womenOnly,
  'amenities': instance.amenities,
  'distance_m': instance.distanceM,
  'open_now': instance.openNow,
  'photo_path': instance.photoPath,
  'payout_fils': instance.payoutFils,
  'status': _$GymStatusEnumMap[instance.status],
};

const _$EmirateEnumMap = {
  Emirate.abuDhabi: 'abu_dhabi',
  Emirate.dubai: 'dubai',
  Emirate.sharjah: 'sharjah',
  Emirate.ajman: 'ajman',
  Emirate.ummAlQuwain: 'umm_al_quwain',
  Emirate.rasAlKhaimah: 'ras_al_khaimah',
  Emirate.fujairah: 'fujairah',
};

const _$GymTierEnumMap = {
  GymTier.standard: 'standard',
  GymTier.premium: 'premium',
};

const _$GymStatusEnumMap = {
  GymStatus.pending: 'pending',
  GymStatus.active: 'active',
  GymStatus.suspended: 'suspended',
};

_GymHours _$GymHoursFromJson(Map<String, dynamic> json) => _GymHours(
  weekday: (json['weekday'] as num).toInt(),
  opens: json['opens'] as String,
  closes: json['closes'] as String,
);

Map<String, dynamic> _$GymHoursToJson(_GymHours instance) => <String, dynamic>{
  'weekday': instance.weekday,
  'opens': instance.opens,
  'closes': instance.closes,
};

_GymRule _$GymRuleFromJson(Map<String, dynamic> json) => _GymRule(
  kind: json['kind'] as String,
  weekday: (json['weekday'] as num?)?.toInt(),
  onDate: json['on_date'] as String?,
  starts: json['starts'] as String?,
  ends: json['ends'] as String?,
);

Map<String, dynamic> _$GymRuleToJson(_GymRule instance) => <String, dynamic>{
  'kind': instance.kind,
  'weekday': instance.weekday,
  'on_date': instance.onDate,
  'starts': instance.starts,
  'ends': instance.ends,
};
