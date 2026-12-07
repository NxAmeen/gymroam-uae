// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'GymRoam UAE';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Try again';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get offlineTitle => 'You are offline';

  @override
  String get offlineBody => 'Check your connection and try again.';

  @override
  String get errorNetwork => 'No connection. Try again.';

  @override
  String get errorAuth => 'Sign-in failed. Check your details.';

  @override
  String get errorValidation => 'Check the highlighted details.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String get setupTitle => 'Setup needed';

  @override
  String get setupBody =>
      'Add the Supabase URL and publishable key to your .env file, then run the app again.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordTooShort => 'Use at least 8 characters';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get checkEmail => 'Check your email to confirm your account.';

  @override
  String get continueWithPhone => 'Continue with phone';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get phoneTitle => 'Verify your phone';

  @override
  String get phoneNumber => 'Mobile number';

  @override
  String get invalidPhone =>
      'Use the international format, for example +9715XXXXXXXX';

  @override
  String get sendCode => 'Send code';

  @override
  String get code => '6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get profileSetupTitle => 'Your details';

  @override
  String get fullName => 'Full name';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get selectDate => 'Select date';

  @override
  String get mustBeAdult => 'You must be 18 or older.';

  @override
  String get gender => 'Gender';

  @override
  String get female => 'Female';

  @override
  String get male => 'Male';

  @override
  String get emergencyName => 'Emergency contact name';

  @override
  String get emergencyPhone => 'Emergency contact number';

  @override
  String get required => 'Required';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get photoNote =>
      'Staff compare this photo at reception. You need it before your first check-in.';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get waiverTitle => 'Terms and waiver';

  @override
  String get waiverPlaceholder =>
      'Draft placeholder. The terms, privacy notice and liability waiver must be supplied by a lawyer before launch.';

  @override
  String get acceptTerms => 'I accept the terms, privacy notice and waiver';

  @override
  String get accept => 'Accept and continue';

  @override
  String get tabHome => 'Home';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabCheckIn => 'Check-in';

  @override
  String get tabTrips => 'Trips';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tripsEmpty => 'No saved gyms yet.';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get noAccessTitle => 'No access';

  @override
  String get noAccessBody => 'This account cannot use this app.';

  @override
  String get scannerTitle => 'Reception';

  @override
  String get portalAdmin => 'Platform admin';

  @override
  String get portalManager => 'Gym manager';

  @override
  String get portalCompany => 'Company admin';

  @override
  String get portalEmpty => 'Nothing here yet.';

  @override
  String get searchHint => 'Search by city, area or gym';

  @override
  String get nearMe => 'Near me';

  @override
  String get openNow => 'Open now';

  @override
  String get womenOnly => 'Women';

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get apply => 'Apply';

  @override
  String get emirate => 'Emirate';

  @override
  String get all => 'All';

  @override
  String get tier => 'Tier';

  @override
  String get tierStandard => 'Standard';

  @override
  String get tierPremium => 'Premium';

  @override
  String get amenities => 'Amenities';

  @override
  String get abuDhabi => 'Abu Dhabi';

  @override
  String get dubai => 'Dubai';

  @override
  String get sharjah => 'Sharjah';

  @override
  String get ajman => 'Ajman';

  @override
  String get ummAlQuwain => 'Umm Al Quwain';

  @override
  String get rasAlKhaimah => 'Ras Al Khaimah';

  @override
  String get fujairah => 'Fujairah';

  @override
  String get amenityWeights => 'Weights';

  @override
  String get amenityCardio => 'Cardio';

  @override
  String get amenityClasses => 'Classes';

  @override
  String get amenityShowers => 'Showers';

  @override
  String get amenityParking => 'Parking';

  @override
  String get amenityPool => 'Pool';

  @override
  String get amenitySauna => 'Sauna';

  @override
  String get amenityPrayerRoom => 'Prayer room';

  @override
  String get listView => 'List';

  @override
  String get mapView => 'Map';

  @override
  String get mapNotConfigured => 'The map is not set up yet. Use the list.';

  @override
  String get noGymsMatch => 'No gyms match your search.';

  @override
  String get noGymsNearby => 'No gyms within range.';

  @override
  String get widerRadius => 'Search a wider area';

  @override
  String get locationDenied =>
      'Location is off. Search by city or area instead.';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get oneVisit => '1 visit';

  @override
  String get twoVisits => '2 visits';

  @override
  String get hours => 'Opening hours';

  @override
  String get allDay => 'Open 24 hours';

  @override
  String get rules => 'Rules';

  @override
  String get ruleWomenGym => 'Women only';

  @override
  String get ruleWomen => 'Women-only hours';

  @override
  String get ruleMen => 'Men-only hours';

  @override
  String get ruleBlackout => 'No pass visits';

  @override
  String get ruleCapacity => 'Limited places each hour';

  @override
  String get everyDay => 'Every day';

  @override
  String get directions => 'Directions';

  @override
  String get saveGym => 'Save gym';

  @override
  String get removeGym => 'Remove from saved';

  @override
  String get gyms => 'Gyms';

  @override
  String get addGym => 'Add gym';

  @override
  String get editGym => 'Edit gym';

  @override
  String get nameEn => 'Name (English)';

  @override
  String get nameAr => 'Name (Arabic)';

  @override
  String get city => 'City';

  @override
  String get area => 'Area';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get payoutAed => 'Payout per visit (AED)';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get outsideUae => 'The location is outside the UAE';

  @override
  String get statusPending => 'Pending approval';

  @override
  String get statusActive => 'Active';

  @override
  String get statusSuspended => 'Suspended';

  @override
  String get approve => 'Approve';

  @override
  String get suspend => 'Suspend';

  @override
  String get opensAt => 'Opens (HH:MM)';

  @override
  String get closesAt => 'Closes (HH:MM)';

  @override
  String get hoursNote =>
      'Applies to every day. Leave empty to keep the current hours.';

  @override
  String get invalidTime => 'Use HH:MM';

  @override
  String get noGymsYet => 'No gyms yet.';

  @override
  String get noPlan => 'You have no active plan.';

  @override
  String get viewPlans => 'View plans';

  @override
  String get plansTitle => 'Plans';

  @override
  String get choosePlan => 'Choose';

  @override
  String get currentPlan => 'Current plan';

  @override
  String get noPlans => 'No plans are available right now.';

  @override
  String planSummary(String visits, String days) {
    return '$visits visits, valid $days days';
  }

  @override
  String get vatIncluded => 'Includes 5% VAT';

  @override
  String get renewsAutomatically => 'Renews automatically until you cancel';

  @override
  String get noAutoRenew => 'Does not renew';

  @override
  String get upgradeNote =>
      'You pay the full price now. A new term starts and your unused visits carry over.';

  @override
  String get continueToPay => 'Continue to payment';

  @override
  String get cancel => 'Cancel';

  @override
  String get testPayment => 'Test payment';

  @override
  String get testPaymentNote =>
      'No money moves. This stands in for the payment page.';

  @override
  String get payNow => 'Pay';

  @override
  String get declinePayment => 'Decline';

  @override
  String get paymentSuccess => 'Your plan is active.';

  @override
  String get paymentFailed => 'Payment was not completed.';

  @override
  String get paymentPending =>
      'Your plan will activate once the payment is confirmed.';

  @override
  String visitsLeft(String count) {
    return '$count visits left';
  }

  @override
  String endsOn(String date) {
    return 'Ends $date';
  }

  @override
  String renewsOn(String date) {
    return 'Renews $date';
  }

  @override
  String frozenUntil(String date) {
    return 'Frozen until $date';
  }

  @override
  String get mySubscription => 'My subscription';

  @override
  String get changePlan => 'Change plan';

  @override
  String get cancelRenewal => 'Cancel renewal';

  @override
  String get cancelRenewalConfirm =>
      'Your plan stays active until it ends and will not renew.';

  @override
  String get resumeRenewal => 'Resume renewal';

  @override
  String get freezePlan => 'Freeze plan';

  @override
  String get freezeNote =>
      'Once a year, 7 to 30 days. Your end date moves back by the same number of days.';

  @override
  String daysCount(String count) {
    return 'Days: $count';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get invoices => 'Invoices';

  @override
  String get noInvoices => 'No invoices yet.';

  @override
  String get shareInvoice => 'Share PDF';

  @override
  String get errorPhoneRequired => 'Verify your phone first.';

  @override
  String get errorProfileRequired => 'Complete your profile first.';

  @override
  String get errorConsentRequired => 'Accept the latest terms first.';

  @override
  String get errorPlanUnavailable => 'This plan is no longer available.';

  @override
  String get errorPlanFrozen => 'Your plan is frozen.';

  @override
  String get errorAlreadySubscribed => 'You already have this plan.';

  @override
  String get errorNotUpgrade =>
      'You can switch to this plan after your current one ends.';

  @override
  String get errorFreezeUsed => 'You have already used your freeze this year.';

  @override
  String get errorFreezeNotAllowed => 'This plan cannot be frozen.';

  @override
  String get errorNoActivePlan => 'You have no active plan.';

  @override
  String get reasonTokenUsed => 'This code was already used.';

  @override
  String get reasonTokenExpired => 'This code has expired. Ask for a new one.';

  @override
  String get reasonTokenInvalid => 'This is not a GymRoam code.';

  @override
  String get reasonWrongDevice => 'This pass is linked to a different phone.';

  @override
  String get reasonNoPlan => 'There is no active plan.';

  @override
  String get reasonPlanFrozen => 'The plan is frozen.';

  @override
  String get reasonNotEnoughVisits => 'Not enough visits left.';

  @override
  String get reasonDailyLimit => 'The daily check-in limit is reached.';

  @override
  String get reasonGymLimit => 'The 30-day limit for this gym is reached.';

  @override
  String get reasonGymInactive => 'This gym is not active.';

  @override
  String get reasonBlackout => 'Pass visits are not accepted at this time.';

  @override
  String get reasonCapacityFull => 'Pass capacity is full for this hour.';

  @override
  String get reasonWomenOnly => 'This time is for women only.';

  @override
  String get reasonMenOnly => 'This time is for men only.';

  @override
  String get reasonTooFar => 'The member’s phone is not at the gym.';

  @override
  String get reasonStaffNotAssigned => 'You are not assigned to this gym.';

  @override
  String get reasonPendingExpired => 'Confirmation took too long. Scan again.';

  @override
  String get reasonStaffDeclined => 'Check-in declined.';

  @override
  String get reasonAlreadyDecided => 'This check-in was already handled.';

  @override
  String get reasonRequestExpired => 'This request has expired.';

  @override
  String get reasonMemberNotFound => 'No member has this phone number.';

  @override
  String get reasonRateLimited => 'Too many attempts. Wait a moment.';

  @override
  String get reasonPhotoRequired => 'Add a profile photo before checking in.';

  @override
  String get reasonDeviceCooldown =>
      'You changed phones recently. Try again later.';

  @override
  String get qrHint => 'Show this code at reception. It renews by itself.';

  @override
  String get useThisPhone => 'Use this phone';

  @override
  String get visitHistory => 'Visit history';

  @override
  String get noVisits => 'No visits yet.';

  @override
  String get visitAccepted => 'Accepted';

  @override
  String manualRequestAsk(String gym) {
    return 'Did you visit $gym?';
  }

  @override
  String get yesIVisited => 'Yes, I visited';

  @override
  String get noIDidNot => 'No';

  @override
  String get scanCode => 'Scan member code';

  @override
  String get checkPhoto => 'Check that the photo matches the person.';

  @override
  String get acceptVisit => 'Accept';

  @override
  String get declineVisit => 'Decline';

  @override
  String get noLocationConfirm =>
      'No location from the member’s phone. I confirm the member is here.';

  @override
  String get checkinAccepted => 'Checked in';

  @override
  String get checkinRefused => 'Not accepted';

  @override
  String get scanNext => 'Next member';

  @override
  String get todaysVisits => 'Today’s visits';

  @override
  String get manualRequest => 'Member has no data';

  @override
  String get memberPhone => 'Member’s phone number';

  @override
  String get manualRequestSent =>
      'Request sent. The member confirms it in the app within 24 hours.';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get reportSent => 'Report sent.';

  @override
  String get send => 'Send';

  @override
  String get noGymAssigned => 'No gym is assigned to your account.';

  @override
  String get members => 'Members';

  @override
  String get payments => 'Payments';

  @override
  String get payouts => 'Payouts';

  @override
  String get plansAdmin => 'Plans';

  @override
  String get fraudFlags => 'Fraud flags';

  @override
  String get ticketsTitle => 'Tickets';

  @override
  String get auditLog => 'Audit log';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get gymProfile => 'Gym and rules';

  @override
  String get staffTitle => 'Staff';

  @override
  String get visitsTitle => 'Visits';

  @override
  String get nothingHere => 'Nothing here yet.';

  @override
  String get searchMembers => 'Search by name or phone';

  @override
  String get resetDevice => 'Reset phone';

  @override
  String get refundAction => 'Refund';

  @override
  String get amountAed => 'Amount (AED)';

  @override
  String get runPayouts => 'Calculate a month';

  @override
  String get monthField => 'Month (YYYY-MM)';

  @override
  String get approvePayout => 'Approve statement';

  @override
  String get markPaid => 'Mark paid';

  @override
  String get viewStatement => 'View statement';

  @override
  String get copyCsv => 'Copy as CSV';

  @override
  String get copied => 'Copied.';

  @override
  String get editAction => 'Edit';

  @override
  String get priceAed => 'Price (AED)';

  @override
  String get visitsCount => 'Visits';

  @override
  String get activate => 'Activate';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get resolve => 'Resolve';

  @override
  String get startTicket => 'Start work';

  @override
  String get closeTicket => 'Close ticket';

  @override
  String get done => 'Done.';

  @override
  String get todayCount => 'Visits today';

  @override
  String get monthCount => 'Visits this month';

  @override
  String get monthEarned => 'Earned this month';

  @override
  String get openingDaily => 'Opening hours (every day)';

  @override
  String get addBlackout => 'Block a date';

  @override
  String get addCapacity => 'Hourly capacity';

  @override
  String get addWomenSlot => 'Women-only hours';

  @override
  String get addMenSlot => 'Men-only hours';

  @override
  String get dateField => 'Date (YYYY-MM-DD)';

  @override
  String get capacityField => 'Check-ins per hour';

  @override
  String get removeAction => 'Remove';

  @override
  String get addStaffAction => 'Add staff';

  @override
  String get support => 'Help and support';

  @override
  String get newTicket => 'New message';

  @override
  String get reportRefused => 'I was refused entry';

  @override
  String get describeProblem => 'What happened?';

  @override
  String get noTickets => 'No messages yet.';

  @override
  String get ticketOpen => 'Open';

  @override
  String get ticketInProgress => 'In progress';

  @override
  String get ticketClosed => 'Closed';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteWarning =>
      'This cannot be undone. Your plan ends now and unused visits are lost. Your personal details are erased. Payment and visit records are kept as the law requires.';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get errorBadStatus => 'The statement is not ready for that step.';

  @override
  String get errorPeriodOpen => 'That month has not finished.';

  @override
  String get errorLastAdmin => 'The only administrator cannot be deleted.';

  @override
  String get lockedFields =>
      'Contact support to change your date of birth or gender.';

  @override
  String get correctIdentity => 'Correct gender and birth date';

  @override
  String get genderCode => 'Gender (female or male)';

  @override
  String get mapAttribution => '© OpenStreetMap contributors';

  @override
  String get findGym => 'Find a gym';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInSubtitle => 'Train at gyms across the UAE with one pass.';

  @override
  String get planInactive => 'Inactive';

  @override
  String userRole(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'member': 'Member',
      'gym_staff': 'Gym staff',
      'gym_manager': 'Gym manager',
      'company_admin': 'Company admin',
      'platform_admin': 'Platform admin',
      'other': '$role',
    });
    return '$_temp0';
  }
}
