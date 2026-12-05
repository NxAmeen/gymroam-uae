import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

String planName(AppLocalizations l, Plan plan) =>
    l.localeName == 'ar' ? plan.nameAr : plan.nameEn;

/// Dates are shown in Dubai time.
String dateText(BuildContext context, DateTime instant) =>
    MaterialLocalizations.of(context).formatMediumDate(dubaiDate(instant));

/// The server's rule codes, in the member's language.
String billingError(AppLocalizations l, Object error) {
  final detail = error is AppFailure ? error.detail ?? '' : '';
  final known = {
    'PHONE_REQUIRED': l.errorPhoneRequired,
    'PROFILE_REQUIRED': l.errorProfileRequired,
    'CONSENT_REQUIRED': l.errorConsentRequired,
    'PLAN_UNAVAILABLE': l.errorPlanUnavailable,
    'PLAN_FROZEN': l.errorPlanFrozen,
    'ALREADY_SUBSCRIBED': l.errorAlreadySubscribed,
    'NOT_AN_UPGRADE': l.errorNotUpgrade,
    'FREEZE_USED': l.errorFreezeUsed,
    'FREEZE_NOT_ALLOWED': l.errorFreezeNotAllowed,
    'NO_ACTIVE_PLAN': l.errorNoActivePlan,
    'RATE_LIMITED': l.reasonRateLimited,
  };
  for (final entry in known.entries) {
    if (detail.contains(entry.key)) return entry.value;
  }
  return failureText(l, error);
}
