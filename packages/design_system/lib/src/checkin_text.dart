import 'package:core/core.dart';
import 'package:localization/localization.dart';

import 'failure_text.dart';

/// A server reason code in the reader's language, or null if it is not one.
String? reasonText(AppLocalizations l, String code) {
  final known = {
    'TOKEN_USED': l.reasonTokenUsed,
    'TOKEN_EXPIRED': l.reasonTokenExpired,
    'TOKEN_INVALID': l.reasonTokenInvalid,
    'WRONG_DEVICE': l.reasonWrongDevice,
    'NO_PLAN': l.reasonNoPlan,
    'PLAN_FROZEN': l.reasonPlanFrozen,
    'NOT_ENOUGH_VISITS': l.reasonNotEnoughVisits,
    'DAILY_LIMIT': l.reasonDailyLimit,
    'GYM_LIMIT': l.reasonGymLimit,
    'GYM_INACTIVE': l.reasonGymInactive,
    'BLACKOUT': l.reasonBlackout,
    'CAPACITY_FULL': l.reasonCapacityFull,
    'WOMEN_ONLY': l.reasonWomenOnly,
    'MEN_ONLY': l.reasonMenOnly,
    'TOO_FAR': l.reasonTooFar,
    'STAFF_NOT_ASSIGNED': l.reasonStaffNotAssigned,
    'PENDING_EXPIRED': l.reasonPendingExpired,
    'STAFF_DECLINED': l.reasonStaffDeclined,
    'ALREADY_DECIDED': l.reasonAlreadyDecided,
    'REQUEST_EXPIRED': l.reasonRequestExpired,
    'MEMBER_NOT_FOUND': l.reasonMemberNotFound,
    'RATE_LIMITED': l.reasonRateLimited,
    'PHOTO_REQUIRED': l.reasonPhotoRequired,
    'DEVICE_COOLDOWN': l.reasonDeviceCooldown,
  };
  for (final entry in known.entries) {
    if (code.contains(entry.key)) return entry.value;
  }
  return null;
}

String checkinError(AppLocalizations l, Object error) =>
    reasonText(l, error is AppFailure ? error.detail ?? '' : '') ??
    failureText(l, error);
