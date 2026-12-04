import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

@freezed
abstract class Profile with _$Profile {
  const Profile._();

  const factory Profile({
    required String userId,
    @Default(UserRole.member) UserRole role,
    String? fullName,
    String? phone,
    DateTime? dob,
    Gender? gender,
    String? photoPath,
    String? emergencyName,
    String? emergencyPhone,
    @Default('en') String locale,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);

  /// The photo is not part of this: it is only required before check-in.
  bool get isComplete =>
      (fullName?.isNotEmpty ?? false) &&
      dob != null &&
      gender != null &&
      (emergencyName?.isNotEmpty ?? false) &&
      (emergencyPhone?.isNotEmpty ?? false);

  bool get hasPhoto => photoPath != null;
}
