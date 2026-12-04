// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  userId: json['user_id'] as String,
  role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']) ?? UserRole.member,
  fullName: json['full_name'] as String?,
  phone: json['phone'] as String?,
  dob: json['dob'] == null ? null : DateTime.parse(json['dob'] as String),
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
  photoPath: json['photo_path'] as String?,
  emergencyName: json['emergency_name'] as String?,
  emergencyPhone: json['emergency_phone'] as String?,
  locale: json['locale'] as String? ?? 'en',
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'user_id': instance.userId,
  'role': _$UserRoleEnumMap[instance.role]!,
  'full_name': instance.fullName,
  'phone': instance.phone,
  'dob': instance.dob?.toIso8601String(),
  'gender': _$GenderEnumMap[instance.gender],
  'photo_path': instance.photoPath,
  'emergency_name': instance.emergencyName,
  'emergency_phone': instance.emergencyPhone,
  'locale': instance.locale,
};

const _$UserRoleEnumMap = {
  UserRole.member: 'member',
  UserRole.gymStaff: 'gym_staff',
  UserRole.gymManager: 'gym_manager',
  UserRole.companyAdmin: 'company_admin',
  UserRole.platformAdmin: 'platform_admin',
};

const _$GenderEnumMap = {Gender.female: 'female', Gender.male: 'male'};
