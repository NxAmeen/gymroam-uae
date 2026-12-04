import 'package:json_annotation/json_annotation.dart';

enum UserRole {
  @JsonValue('member')
  member,
  @JsonValue('gym_staff')
  gymStaff,
  @JsonValue('gym_manager')
  gymManager,
  @JsonValue('company_admin')
  companyAdmin,
  @JsonValue('platform_admin')
  platformAdmin,
}

enum Gender { female, male }

enum SocialProvider { google, apple }
