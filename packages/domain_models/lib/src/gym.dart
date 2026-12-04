import 'package:freezed_annotation/freezed_annotation.dart';

part 'gym.freezed.dart';
part 'gym.g.dart';

enum Emirate {
  @JsonValue('abu_dhabi')
  abuDhabi,
  @JsonValue('dubai')
  dubai,
  @JsonValue('sharjah')
  sharjah,
  @JsonValue('ajman')
  ajman,
  @JsonValue('umm_al_quwain')
  ummAlQuwain,
  @JsonValue('ras_al_khaimah')
  rasAlKhaimah,
  @JsonValue('fujairah')
  fujairah,
}

enum GymTier { standard, premium }

enum GymStatus { pending, active, suspended }

/// Amenity codes stored in the database.
const amenityCodes = [
  'weights',
  'cardio',
  'classes',
  'showers',
  'parking',
  'pool',
  'sauna',
  'prayer_room',
];

@freezed
abstract class Gym with _$Gym {
  const factory Gym({
    required String id,
    required String nameEn,
    required String nameAr,
    required Emirate emirate,
    required String city,
    required String area,
    required double lat,
    required double lng,
    @Default(GymTier.standard) GymTier tier,
    @Default(1) int visitCost,
    @Default(false) bool womenOnly,
    @Default(<String>[]) List<String> amenities,
    double? distanceM,
    @Default(false) bool openNow,
    String? photoPath,
    // Filled only for platform admins.
    int? payoutFils,
    GymStatus? status,
  }) = _Gym;

  factory Gym.fromJson(Map<String, dynamic> json) => _$GymFromJson(json);
}

/// weekday is ISO: 1 = Monday. Times are "HH:mm" in Dubai.
@freezed
abstract class GymHours with _$GymHours {
  const factory GymHours({
    required int weekday,
    required String opens,
    required String closes,
  }) = _GymHours;

  factory GymHours.fromJson(Map<String, dynamic> json) =>
      _$GymHoursFromJson(json);
}

@freezed
abstract class GymRule with _$GymRule {
  const factory GymRule({
    required String kind,
    int? weekday,
    String? onDate,
    String? starts,
    String? ends,
  }) = _GymRule;

  factory GymRule.fromJson(Map<String, dynamic> json) =>
      _$GymRuleFromJson(json);
}

class GymDetail {
  const GymDetail({
    required this.gym,
    this.hours = const [],
    this.rules = const [],
    this.photoUrls = const [],
  });

  final Gym gym;
  final List<GymHours> hours;
  final List<GymRule> rules;
  final List<String> photoUrls;
}

@freezed
abstract class GymFilter with _$GymFilter {
  const factory GymFilter({
    @Default('') String query,
    Emirate? emirate,
    GymTier? tier,
    @Default(<String>{}) Set<String> amenities,
    @Default(false) bool openNow,
    @Default(false) bool womenOnly,
    double? lat,
    double? lng,
    int? radiusM,
  }) = _GymFilter;
}

/// All methods throw AppFailure.
abstract interface class GymRepository {
  Future<List<Gym>> search(GymFilter filter);
  Future<GymDetail> detail(String id);
  Future<Set<String>> favouriteIds();
  Future<List<Gym>> favourites();
  Future<void> setFavourite(String id, bool saved);
}

/// Platform admin only; the database enforces it.
abstract interface class AdminGymRepository {
  Future<List<Gym>> list();

  /// An empty id creates a pending gym. Returns the id.
  Future<String> save(Gym gym);
  Future<void> setStatus(String id, GymStatus status);
  Future<List<GymHours>> hours(String id);
  Future<void> setHours(String id, List<GymHours> hours);
  Future<void> addPhoto(String gymId, List<int> bytes, String extension);
}
