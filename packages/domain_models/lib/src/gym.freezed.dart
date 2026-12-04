// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gym.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Gym {

 String get id; String get nameEn; String get nameAr; Emirate get emirate; String get city; String get area; double get lat; double get lng; GymTier get tier; int get visitCost; bool get womenOnly; List<String> get amenities; double? get distanceM; bool get openNow; String? get photoPath; int? get payoutFils; GymStatus? get status;
/// Create a copy of Gym
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GymCopyWith<Gym> get copyWith => _$GymCopyWithImpl<Gym>(this as Gym, _$identity);

  /// Serializes this Gym to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Gym;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Gym&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.emirate, _this.emirate) || other.emirate == _this.emirate)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.area, _this.area) || other.area == _this.area)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.visitCost, _this.visitCost) || other.visitCost == _this.visitCost)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.openNow, _this.openNow) || other.openNow == _this.openNow)&&(identical(other.photoPath, _this.photoPath) || other.photoPath == _this.photoPath)&&(identical(other.payoutFils, _this.payoutFils) || other.payoutFils == _this.payoutFils)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Gym;
  return Object.hash(runtimeType,_this.id,_this.nameEn,_this.nameAr,_this.emirate,_this.city,_this.area,_this.lat,_this.lng,_this.tier,_this.visitCost,_this.womenOnly,const DeepCollectionEquality().hash(_this.amenities),_this.distanceM,_this.openNow,_this.photoPath,_this.payoutFils,_this.status);
}

@override
String toString() {
  final _this = this as Gym;
  return 'Gym(id: ${_this.id}, nameEn: ${_this.nameEn}, nameAr: ${_this.nameAr}, emirate: ${_this.emirate}, city: ${_this.city}, area: ${_this.area}, lat: ${_this.lat}, lng: ${_this.lng}, tier: ${_this.tier}, visitCost: ${_this.visitCost}, womenOnly: ${_this.womenOnly}, amenities: ${_this.amenities}, distanceM: ${_this.distanceM}, openNow: ${_this.openNow}, photoPath: ${_this.photoPath}, payoutFils: ${_this.payoutFils}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $GymCopyWith<$Res>  {
  factory $GymCopyWith(Gym value, $Res Function(Gym) _then) = _$GymCopyWithImpl;
@useResult
$Res call({
 String id, String nameEn, String nameAr, Emirate emirate, String city, String area, double lat, double lng, GymTier tier, int visitCost, bool womenOnly, List<String> amenities, double? distanceM, bool openNow, String? photoPath, int? payoutFils, GymStatus? status
});




}
/// @nodoc
class _$GymCopyWithImpl<$Res>
    implements $GymCopyWith<$Res> {
  _$GymCopyWithImpl(this._self, this._then);

  final Gym _self;
  final $Res Function(Gym) _then;

/// Create a copy of Gym
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameEn = null,Object? nameAr = null,Object? emirate = null,Object? city = null,Object? area = null,Object? lat = null,Object? lng = null,Object? tier = null,Object? visitCost = null,Object? womenOnly = null,Object? amenities = null,Object? distanceM = freezed,Object? openNow = null,Object? photoPath = freezed,Object? payoutFils = freezed,Object? status = freezed,}) {
  return _then(Gym(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,emirate: null == emirate ? _self.emirate : emirate // ignore: cast_nullable_to_non_nullable
as Emirate,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as GymTier,visitCost: null == visitCost ? _self.visitCost : visitCost // ignore: cast_nullable_to_non_nullable
as int,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as double?,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,payoutFils: freezed == payoutFils ? _self.payoutFils : payoutFils // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GymStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [Gym].
extension GymPatterns on Gym {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Gym value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Gym() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Gym value)  $default,){
final _that = this;
switch (_that) {
case _Gym():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Gym value)?  $default,){
final _that = this;
switch (_that) {
case _Gym() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nameEn,  String nameAr,  Emirate emirate,  String city,  String area,  double lat,  double lng,  GymTier tier,  int visitCost,  bool womenOnly,  List<String> amenities,  double? distanceM,  bool openNow,  String? photoPath,  int? payoutFils,  GymStatus? status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Gym() when $default != null:
return $default(_that.id,_that.nameEn,_that.nameAr,_that.emirate,_that.city,_that.area,_that.lat,_that.lng,_that.tier,_that.visitCost,_that.womenOnly,_that.amenities,_that.distanceM,_that.openNow,_that.photoPath,_that.payoutFils,_that.status);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nameEn,  String nameAr,  Emirate emirate,  String city,  String area,  double lat,  double lng,  GymTier tier,  int visitCost,  bool womenOnly,  List<String> amenities,  double? distanceM,  bool openNow,  String? photoPath,  int? payoutFils,  GymStatus? status)  $default,) {final _that = this;
switch (_that) {
case _Gym():
return $default(_that.id,_that.nameEn,_that.nameAr,_that.emirate,_that.city,_that.area,_that.lat,_that.lng,_that.tier,_that.visitCost,_that.womenOnly,_that.amenities,_that.distanceM,_that.openNow,_that.photoPath,_that.payoutFils,_that.status);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nameEn,  String nameAr,  Emirate emirate,  String city,  String area,  double lat,  double lng,  GymTier tier,  int visitCost,  bool womenOnly,  List<String> amenities,  double? distanceM,  bool openNow,  String? photoPath,  int? payoutFils,  GymStatus? status)?  $default,) {final _that = this;
switch (_that) {
case _Gym() when $default != null:
return $default(_that.id,_that.nameEn,_that.nameAr,_that.emirate,_that.city,_that.area,_that.lat,_that.lng,_that.tier,_that.visitCost,_that.womenOnly,_that.amenities,_that.distanceM,_that.openNow,_that.photoPath,_that.payoutFils,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Gym implements Gym {
  const _Gym({required this.id, required this.nameEn, required this.nameAr, required this.emirate, required this.city, required this.area, required this.lat, required this.lng, this.tier = GymTier.standard, this.visitCost = 1, this.womenOnly = false,  List<String> amenities = const <String>[], this.distanceM, this.openNow = false, this.photoPath, this.payoutFils, this.status}): _amenities = amenities;
  factory _Gym.fromJson(Map<String, dynamic> json) => _$GymFromJson(json);

@override final  String id;
@override final  String nameEn;
@override final  String nameAr;
@override final  Emirate emirate;
@override final  String city;
@override final  String area;
@override final  double lat;
@override final  double lng;
@override@JsonKey() final  GymTier tier;
@override@JsonKey() final  int visitCost;
@override@JsonKey() final  bool womenOnly;
 final  List<String> _amenities;
@override@JsonKey() List<String> get amenities {
  if (_amenities is EqualUnmodifiableListView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_amenities);
}

@override final  double? distanceM;
@override@JsonKey() final  bool openNow;
@override final  String? photoPath;
@override final  int? payoutFils;
@override final  GymStatus? status;

/// Create a copy of Gym
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GymCopyWith<_Gym> get copyWith => __$GymCopyWithImpl<_Gym>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GymToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Gym&&(identical(other.id, id) || other.id == id)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.emirate, emirate) || other.emirate == emirate)&&(identical(other.city, city) || other.city == city)&&(identical(other.area, area) || other.area == area)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.visitCost, visitCost) || other.visitCost == visitCost)&&(identical(other.womenOnly, womenOnly) || other.womenOnly == womenOnly)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.openNow, openNow) || other.openNow == openNow)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.payoutFils, payoutFils) || other.payoutFils == payoutFils)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nameEn,nameAr,emirate,city,area,lat,lng,tier,visitCost,womenOnly,const DeepCollectionEquality().hash(_amenities),distanceM,openNow,photoPath,payoutFils,status);
}

@override
String toString() {
    return 'Gym(id: $id, nameEn: $nameEn, nameAr: $nameAr, emirate: $emirate, city: $city, area: $area, lat: $lat, lng: $lng, tier: $tier, visitCost: $visitCost, womenOnly: $womenOnly, amenities: $amenities, distanceM: $distanceM, openNow: $openNow, photoPath: $photoPath, payoutFils: $payoutFils, status: $status)';
}


}

/// @nodoc
abstract mixin class _$GymCopyWith<$Res> implements $GymCopyWith<$Res> {
  factory _$GymCopyWith(_Gym value, $Res Function(_Gym) _then) = __$GymCopyWithImpl;
@override @useResult
$Res call({
 String id, String nameEn, String nameAr, Emirate emirate, String city, String area, double lat, double lng, GymTier tier, int visitCost, bool womenOnly, List<String> amenities, double? distanceM, bool openNow, String? photoPath, int? payoutFils, GymStatus? status
});




}
/// @nodoc
class __$GymCopyWithImpl<$Res>
    implements _$GymCopyWith<$Res> {
  __$GymCopyWithImpl(this._self, this._then);

  final _Gym _self;
  final $Res Function(_Gym) _then;

/// Create a copy of Gym
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameEn = null,Object? nameAr = null,Object? emirate = null,Object? city = null,Object? area = null,Object? lat = null,Object? lng = null,Object? tier = null,Object? visitCost = null,Object? womenOnly = null,Object? amenities = null,Object? distanceM = freezed,Object? openNow = null,Object? photoPath = freezed,Object? payoutFils = freezed,Object? status = freezed,}) {
  return _then(_Gym(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,emirate: null == emirate ? _self.emirate : emirate // ignore: cast_nullable_to_non_nullable
as Emirate,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as GymTier,visitCost: null == visitCost ? _self.visitCost : visitCost // ignore: cast_nullable_to_non_nullable
as int,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as List<String>,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as double?,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,payoutFils: freezed == payoutFils ? _self.payoutFils : payoutFils // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GymStatus?,
  ));
}


}


/// @nodoc
mixin _$GymHours {

 int get weekday; String get opens; String get closes;
/// Create a copy of GymHours
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GymHoursCopyWith<GymHours> get copyWith => _$GymHoursCopyWithImpl<GymHours>(this as GymHours, _$identity);

  /// Serializes this GymHours to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GymHours;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymHours&&(identical(other.weekday, _this.weekday) || other.weekday == _this.weekday)&&(identical(other.opens, _this.opens) || other.opens == _this.opens)&&(identical(other.closes, _this.closes) || other.closes == _this.closes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GymHours;
  return Object.hash(runtimeType,_this.weekday,_this.opens,_this.closes);
}

@override
String toString() {
  final _this = this as GymHours;
  return 'GymHours(weekday: ${_this.weekday}, opens: ${_this.opens}, closes: ${_this.closes})';
}


}

/// @nodoc
abstract mixin class $GymHoursCopyWith<$Res>  {
  factory $GymHoursCopyWith(GymHours value, $Res Function(GymHours) _then) = _$GymHoursCopyWithImpl;
@useResult
$Res call({
 int weekday, String opens, String closes
});




}
/// @nodoc
class _$GymHoursCopyWithImpl<$Res>
    implements $GymHoursCopyWith<$Res> {
  _$GymHoursCopyWithImpl(this._self, this._then);

  final GymHours _self;
  final $Res Function(GymHours) _then;

/// Create a copy of GymHours
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weekday = null,Object? opens = null,Object? closes = null,}) {
  return _then(GymHours(
weekday: null == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int,opens: null == opens ? _self.opens : opens // ignore: cast_nullable_to_non_nullable
as String,closes: null == closes ? _self.closes : closes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GymHours].
extension GymHoursPatterns on GymHours {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GymHours value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GymHours() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GymHours value)  $default,){
final _that = this;
switch (_that) {
case _GymHours():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GymHours value)?  $default,){
final _that = this;
switch (_that) {
case _GymHours() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int weekday,  String opens,  String closes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GymHours() when $default != null:
return $default(_that.weekday,_that.opens,_that.closes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int weekday,  String opens,  String closes)  $default,) {final _that = this;
switch (_that) {
case _GymHours():
return $default(_that.weekday,_that.opens,_that.closes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int weekday,  String opens,  String closes)?  $default,) {final _that = this;
switch (_that) {
case _GymHours() when $default != null:
return $default(_that.weekday,_that.opens,_that.closes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GymHours implements GymHours {
  const _GymHours({required this.weekday, required this.opens, required this.closes});
  factory _GymHours.fromJson(Map<String, dynamic> json) => _$GymHoursFromJson(json);

@override final  int weekday;
@override final  String opens;
@override final  String closes;

/// Create a copy of GymHours
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GymHoursCopyWith<_GymHours> get copyWith => __$GymHoursCopyWithImpl<_GymHours>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GymHoursToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GymHours&&(identical(other.weekday, weekday) || other.weekday == weekday)&&(identical(other.opens, opens) || other.opens == opens)&&(identical(other.closes, closes) || other.closes == closes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,weekday,opens,closes);
}

@override
String toString() {
    return 'GymHours(weekday: $weekday, opens: $opens, closes: $closes)';
}


}

/// @nodoc
abstract mixin class _$GymHoursCopyWith<$Res> implements $GymHoursCopyWith<$Res> {
  factory _$GymHoursCopyWith(_GymHours value, $Res Function(_GymHours) _then) = __$GymHoursCopyWithImpl;
@override @useResult
$Res call({
 int weekday, String opens, String closes
});




}
/// @nodoc
class __$GymHoursCopyWithImpl<$Res>
    implements _$GymHoursCopyWith<$Res> {
  __$GymHoursCopyWithImpl(this._self, this._then);

  final _GymHours _self;
  final $Res Function(_GymHours) _then;

/// Create a copy of GymHours
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weekday = null,Object? opens = null,Object? closes = null,}) {
  return _then(_GymHours(
weekday: null == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int,opens: null == opens ? _self.opens : opens // ignore: cast_nullable_to_non_nullable
as String,closes: null == closes ? _self.closes : closes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$GymRule {

 String get kind; int? get weekday; String? get onDate; String? get starts; String? get ends;
/// Create a copy of GymRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GymRuleCopyWith<GymRule> get copyWith => _$GymRuleCopyWithImpl<GymRule>(this as GymRule, _$identity);

  /// Serializes this GymRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GymRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymRule&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.weekday, _this.weekday) || other.weekday == _this.weekday)&&(identical(other.onDate, _this.onDate) || other.onDate == _this.onDate)&&(identical(other.starts, _this.starts) || other.starts == _this.starts)&&(identical(other.ends, _this.ends) || other.ends == _this.ends));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GymRule;
  return Object.hash(runtimeType,_this.kind,_this.weekday,_this.onDate,_this.starts,_this.ends);
}

@override
String toString() {
  final _this = this as GymRule;
  return 'GymRule(kind: ${_this.kind}, weekday: ${_this.weekday}, onDate: ${_this.onDate}, starts: ${_this.starts}, ends: ${_this.ends})';
}


}

/// @nodoc
abstract mixin class $GymRuleCopyWith<$Res>  {
  factory $GymRuleCopyWith(GymRule value, $Res Function(GymRule) _then) = _$GymRuleCopyWithImpl;
@useResult
$Res call({
 String kind, int? weekday, String? onDate, String? starts, String? ends
});




}
/// @nodoc
class _$GymRuleCopyWithImpl<$Res>
    implements $GymRuleCopyWith<$Res> {
  _$GymRuleCopyWithImpl(this._self, this._then);

  final GymRule _self;
  final $Res Function(GymRule) _then;

/// Create a copy of GymRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? weekday = freezed,Object? onDate = freezed,Object? starts = freezed,Object? ends = freezed,}) {
  return _then(GymRule(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int?,onDate: freezed == onDate ? _self.onDate : onDate // ignore: cast_nullable_to_non_nullable
as String?,starts: freezed == starts ? _self.starts : starts // ignore: cast_nullable_to_non_nullable
as String?,ends: freezed == ends ? _self.ends : ends // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GymRule].
extension GymRulePatterns on GymRule {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GymRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GymRule() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GymRule value)  $default,){
final _that = this;
switch (_that) {
case _GymRule():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GymRule value)?  $default,){
final _that = this;
switch (_that) {
case _GymRule() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  int? weekday,  String? onDate,  String? starts,  String? ends)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GymRule() when $default != null:
return $default(_that.kind,_that.weekday,_that.onDate,_that.starts,_that.ends);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  int? weekday,  String? onDate,  String? starts,  String? ends)  $default,) {final _that = this;
switch (_that) {
case _GymRule():
return $default(_that.kind,_that.weekday,_that.onDate,_that.starts,_that.ends);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  int? weekday,  String? onDate,  String? starts,  String? ends)?  $default,) {final _that = this;
switch (_that) {
case _GymRule() when $default != null:
return $default(_that.kind,_that.weekday,_that.onDate,_that.starts,_that.ends);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GymRule implements GymRule {
  const _GymRule({required this.kind, this.weekday, this.onDate, this.starts, this.ends});
  factory _GymRule.fromJson(Map<String, dynamic> json) => _$GymRuleFromJson(json);

@override final  String kind;
@override final  int? weekday;
@override final  String? onDate;
@override final  String? starts;
@override final  String? ends;

/// Create a copy of GymRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GymRuleCopyWith<_GymRule> get copyWith => __$GymRuleCopyWithImpl<_GymRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GymRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GymRule&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.weekday, weekday) || other.weekday == weekday)&&(identical(other.onDate, onDate) || other.onDate == onDate)&&(identical(other.starts, starts) || other.starts == starts)&&(identical(other.ends, ends) || other.ends == ends));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,weekday,onDate,starts,ends);
}

@override
String toString() {
    return 'GymRule(kind: $kind, weekday: $weekday, onDate: $onDate, starts: $starts, ends: $ends)';
}


}

/// @nodoc
abstract mixin class _$GymRuleCopyWith<$Res> implements $GymRuleCopyWith<$Res> {
  factory _$GymRuleCopyWith(_GymRule value, $Res Function(_GymRule) _then) = __$GymRuleCopyWithImpl;
@override @useResult
$Res call({
 String kind, int? weekday, String? onDate, String? starts, String? ends
});




}
/// @nodoc
class __$GymRuleCopyWithImpl<$Res>
    implements _$GymRuleCopyWith<$Res> {
  __$GymRuleCopyWithImpl(this._self, this._then);

  final _GymRule _self;
  final $Res Function(_GymRule) _then;

/// Create a copy of GymRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? weekday = freezed,Object? onDate = freezed,Object? starts = freezed,Object? ends = freezed,}) {
  return _then(_GymRule(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int?,onDate: freezed == onDate ? _self.onDate : onDate // ignore: cast_nullable_to_non_nullable
as String?,starts: freezed == starts ? _self.starts : starts // ignore: cast_nullable_to_non_nullable
as String?,ends: freezed == ends ? _self.ends : ends // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GymFilter {

 String get query; Emirate? get emirate; GymTier? get tier; Set<String> get amenities; bool get openNow; bool get womenOnly; double? get lat; double? get lng; int? get radiusM;
/// Create a copy of GymFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GymFilterCopyWith<GymFilter> get copyWith => _$GymFilterCopyWithImpl<GymFilter>(this as GymFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GymFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GymFilter&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.emirate, _this.emirate) || other.emirate == _this.emirate)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&const DeepCollectionEquality().equals(other.amenities, _this.amenities)&&(identical(other.openNow, _this.openNow) || other.openNow == _this.openNow)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.radiusM, _this.radiusM) || other.radiusM == _this.radiusM));
}


@override
int get hashCode {
  final _this = this as GymFilter;
  return Object.hash(runtimeType,_this.query,_this.emirate,_this.tier,const DeepCollectionEquality().hash(_this.amenities),_this.openNow,_this.womenOnly,_this.lat,_this.lng,_this.radiusM);
}

@override
String toString() {
  final _this = this as GymFilter;
  return 'GymFilter(query: ${_this.query}, emirate: ${_this.emirate}, tier: ${_this.tier}, amenities: ${_this.amenities}, openNow: ${_this.openNow}, womenOnly: ${_this.womenOnly}, lat: ${_this.lat}, lng: ${_this.lng}, radiusM: ${_this.radiusM})';
}


}

/// @nodoc
abstract mixin class $GymFilterCopyWith<$Res>  {
  factory $GymFilterCopyWith(GymFilter value, $Res Function(GymFilter) _then) = _$GymFilterCopyWithImpl;
@useResult
$Res call({
 String query, Emirate? emirate, GymTier? tier, Set<String> amenities, bool openNow, bool womenOnly, double? lat, double? lng, int? radiusM
});




}
/// @nodoc
class _$GymFilterCopyWithImpl<$Res>
    implements $GymFilterCopyWith<$Res> {
  _$GymFilterCopyWithImpl(this._self, this._then);

  final GymFilter _self;
  final $Res Function(GymFilter) _then;

/// Create a copy of GymFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? emirate = freezed,Object? tier = freezed,Object? amenities = null,Object? openNow = null,Object? womenOnly = null,Object? lat = freezed,Object? lng = freezed,Object? radiusM = freezed,}) {
  return _then(GymFilter(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,emirate: freezed == emirate ? _self.emirate : emirate // ignore: cast_nullable_to_non_nullable
as Emirate?,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as GymTier?,amenities: null == amenities ? _self.amenities : amenities // ignore: cast_nullable_to_non_nullable
as Set<String>,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,radiusM: freezed == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [GymFilter].
extension GymFilterPatterns on GymFilter {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GymFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GymFilter() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GymFilter value)  $default,){
final _that = this;
switch (_that) {
case _GymFilter():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GymFilter value)?  $default,){
final _that = this;
switch (_that) {
case _GymFilter() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  Emirate? emirate,  GymTier? tier,  Set<String> amenities,  bool openNow,  bool womenOnly,  double? lat,  double? lng,  int? radiusM)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GymFilter() when $default != null:
return $default(_that.query,_that.emirate,_that.tier,_that.amenities,_that.openNow,_that.womenOnly,_that.lat,_that.lng,_that.radiusM);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  Emirate? emirate,  GymTier? tier,  Set<String> amenities,  bool openNow,  bool womenOnly,  double? lat,  double? lng,  int? radiusM)  $default,) {final _that = this;
switch (_that) {
case _GymFilter():
return $default(_that.query,_that.emirate,_that.tier,_that.amenities,_that.openNow,_that.womenOnly,_that.lat,_that.lng,_that.radiusM);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  Emirate? emirate,  GymTier? tier,  Set<String> amenities,  bool openNow,  bool womenOnly,  double? lat,  double? lng,  int? radiusM)?  $default,) {final _that = this;
switch (_that) {
case _GymFilter() when $default != null:
return $default(_that.query,_that.emirate,_that.tier,_that.amenities,_that.openNow,_that.womenOnly,_that.lat,_that.lng,_that.radiusM);case _:
  return null;

}
}

}

/// @nodoc


class _GymFilter implements GymFilter {
  const _GymFilter({this.query = '', this.emirate, this.tier,  Set<String> amenities = const <String>{}, this.openNow = false, this.womenOnly = false, this.lat, this.lng, this.radiusM}): _amenities = amenities;
  

@override@JsonKey() final  String query;
@override final  Emirate? emirate;
@override final  GymTier? tier;
 final  Set<String> _amenities;
@override@JsonKey() Set<String> get amenities {
  if (_amenities is EqualUnmodifiableSetView) return _amenities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_amenities);
}

@override@JsonKey() final  bool openNow;
@override@JsonKey() final  bool womenOnly;
@override final  double? lat;
@override final  double? lng;
@override final  int? radiusM;

/// Create a copy of GymFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GymFilterCopyWith<_GymFilter> get copyWith => __$GymFilterCopyWithImpl<_GymFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GymFilter&&(identical(other.query, query) || other.query == query)&&(identical(other.emirate, emirate) || other.emirate == emirate)&&(identical(other.tier, tier) || other.tier == tier)&&const DeepCollectionEquality().equals(other.amenities, _amenities)&&(identical(other.openNow, openNow) || other.openNow == openNow)&&(identical(other.womenOnly, womenOnly) || other.womenOnly == womenOnly)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.radiusM, radiusM) || other.radiusM == radiusM));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,emirate,tier,const DeepCollectionEquality().hash(_amenities),openNow,womenOnly,lat,lng,radiusM);
}

@override
String toString() {
    return 'GymFilter(query: $query, emirate: $emirate, tier: $tier, amenities: $amenities, openNow: $openNow, womenOnly: $womenOnly, lat: $lat, lng: $lng, radiusM: $radiusM)';
}


}

/// @nodoc
abstract mixin class _$GymFilterCopyWith<$Res> implements $GymFilterCopyWith<$Res> {
  factory _$GymFilterCopyWith(_GymFilter value, $Res Function(_GymFilter) _then) = __$GymFilterCopyWithImpl;
@override @useResult
$Res call({
 String query, Emirate? emirate, GymTier? tier, Set<String> amenities, bool openNow, bool womenOnly, double? lat, double? lng, int? radiusM
});




}
/// @nodoc
class __$GymFilterCopyWithImpl<$Res>
    implements _$GymFilterCopyWith<$Res> {
  __$GymFilterCopyWithImpl(this._self, this._then);

  final _GymFilter _self;
  final $Res Function(_GymFilter) _then;

/// Create a copy of GymFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? emirate = freezed,Object? tier = freezed,Object? amenities = null,Object? openNow = null,Object? womenOnly = null,Object? lat = freezed,Object? lng = freezed,Object? radiusM = freezed,}) {
  return _then(_GymFilter(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,emirate: freezed == emirate ? _self.emirate : emirate // ignore: cast_nullable_to_non_nullable
as Emirate?,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as GymTier?,amenities: null == amenities ? _self._amenities : amenities // ignore: cast_nullable_to_non_nullable
as Set<String>,openNow: null == openNow ? _self.openNow : openNow // ignore: cast_nullable_to_non_nullable
as bool,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,radiusM: freezed == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
