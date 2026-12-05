import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'GymRoam UAE'**
  String get appName;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get offlineBody;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again.'**
  String get errorNetwork;

  /// No description provided for @errorAuth.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Check your details.'**
  String get errorAuth;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted details.'**
  String get errorValidation;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup needed'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'Add the Supabase URL and publishable key to your .env file, then run the app again.'**
  String get setupBody;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @checkEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account.'**
  String get checkEmail;

  /// No description provided for @continueWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Continue with phone'**
  String get continueWithPhone;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @phoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get phoneTitle;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneNumber;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Use the international format, for example +9715XXXXXXXX'**
  String get invalidPhone;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get code;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get profileSetupTitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @mustBeAdult.
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older.'**
  String get mustBeAdult;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @emergencyName.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact name'**
  String get emergencyName;

  /// No description provided for @emergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact number'**
  String get emergencyPhone;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @photoNote.
  ///
  /// In en, this message translates to:
  /// **'Staff compare this photo at reception. You need it before your first check-in.'**
  String get photoNote;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @waiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and waiver'**
  String get waiverTitle;

  /// No description provided for @waiverPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Draft placeholder. The terms, privacy notice and liability waiver must be supplied by a lawyer before launch.'**
  String get waiverPlaceholder;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms, privacy notice and waiver'**
  String get acceptTerms;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept and continue'**
  String get accept;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get tabCheckIn;

  /// No description provided for @tabTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get tabTrips;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tripsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved gyms yet.'**
  String get tripsEmpty;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @noAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get noAccessTitle;

  /// No description provided for @noAccessBody.
  ///
  /// In en, this message translates to:
  /// **'This account cannot use this app.'**
  String get noAccessBody;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Reception'**
  String get scannerTitle;

  /// No description provided for @scannerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Scanning is not available yet.'**
  String get scannerEmpty;

  /// No description provided for @portalAdmin.
  ///
  /// In en, this message translates to:
  /// **'Platform admin'**
  String get portalAdmin;

  /// No description provided for @portalManager.
  ///
  /// In en, this message translates to:
  /// **'Gym manager'**
  String get portalManager;

  /// No description provided for @portalCompany.
  ///
  /// In en, this message translates to:
  /// **'Company admin'**
  String get portalCompany;

  /// No description provided for @portalEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get portalEmpty;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by city, area or gym'**
  String get searchHint;

  /// No description provided for @nearMe.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get nearMe;

  /// No description provided for @openNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get openNow;

  /// No description provided for @womenOnly.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get womenOnly;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @emirate.
  ///
  /// In en, this message translates to:
  /// **'Emirate'**
  String get emirate;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @tier.
  ///
  /// In en, this message translates to:
  /// **'Tier'**
  String get tier;

  /// No description provided for @tierStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get tierStandard;

  /// No description provided for @tierPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get tierPremium;

  /// No description provided for @amenities.
  ///
  /// In en, this message translates to:
  /// **'Amenities'**
  String get amenities;

  /// No description provided for @abuDhabi.
  ///
  /// In en, this message translates to:
  /// **'Abu Dhabi'**
  String get abuDhabi;

  /// No description provided for @dubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get dubai;

  /// No description provided for @sharjah.
  ///
  /// In en, this message translates to:
  /// **'Sharjah'**
  String get sharjah;

  /// No description provided for @ajman.
  ///
  /// In en, this message translates to:
  /// **'Ajman'**
  String get ajman;

  /// No description provided for @ummAlQuwain.
  ///
  /// In en, this message translates to:
  /// **'Umm Al Quwain'**
  String get ummAlQuwain;

  /// No description provided for @rasAlKhaimah.
  ///
  /// In en, this message translates to:
  /// **'Ras Al Khaimah'**
  String get rasAlKhaimah;

  /// No description provided for @fujairah.
  ///
  /// In en, this message translates to:
  /// **'Fujairah'**
  String get fujairah;

  /// No description provided for @amenityWeights.
  ///
  /// In en, this message translates to:
  /// **'Weights'**
  String get amenityWeights;

  /// No description provided for @amenityCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get amenityCardio;

  /// No description provided for @amenityClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get amenityClasses;

  /// No description provided for @amenityShowers.
  ///
  /// In en, this message translates to:
  /// **'Showers'**
  String get amenityShowers;

  /// No description provided for @amenityParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get amenityParking;

  /// No description provided for @amenityPool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get amenityPool;

  /// No description provided for @amenitySauna.
  ///
  /// In en, this message translates to:
  /// **'Sauna'**
  String get amenitySauna;

  /// No description provided for @amenityPrayerRoom.
  ///
  /// In en, this message translates to:
  /// **'Prayer room'**
  String get amenityPrayerRoom;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listView;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapView;

  /// No description provided for @mapNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The map is not set up yet. Use the list.'**
  String get mapNotConfigured;

  /// No description provided for @noGymsMatch.
  ///
  /// In en, this message translates to:
  /// **'No gyms match your search.'**
  String get noGymsMatch;

  /// No description provided for @noGymsNearby.
  ///
  /// In en, this message translates to:
  /// **'No gyms within range.'**
  String get noGymsNearby;

  /// No description provided for @widerRadius.
  ///
  /// In en, this message translates to:
  /// **'Search a wider area'**
  String get widerRadius;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is off. Search by city or area instead.'**
  String get locationDenied;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @oneVisit.
  ///
  /// In en, this message translates to:
  /// **'1 visit'**
  String get oneVisit;

  /// No description provided for @twoVisits.
  ///
  /// In en, this message translates to:
  /// **'2 visits'**
  String get twoVisits;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get hours;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'Open 24 hours'**
  String get allDay;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rules;

  /// No description provided for @ruleWomenGym.
  ///
  /// In en, this message translates to:
  /// **'Women only'**
  String get ruleWomenGym;

  /// No description provided for @ruleWomen.
  ///
  /// In en, this message translates to:
  /// **'Women-only hours'**
  String get ruleWomen;

  /// No description provided for @ruleMen.
  ///
  /// In en, this message translates to:
  /// **'Men-only hours'**
  String get ruleMen;

  /// No description provided for @ruleBlackout.
  ///
  /// In en, this message translates to:
  /// **'No pass visits'**
  String get ruleBlackout;

  /// No description provided for @ruleCapacity.
  ///
  /// In en, this message translates to:
  /// **'Limited places each hour'**
  String get ruleCapacity;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @saveGym.
  ///
  /// In en, this message translates to:
  /// **'Save gym'**
  String get saveGym;

  /// No description provided for @removeGym.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeGym;

  /// No description provided for @gyms.
  ///
  /// In en, this message translates to:
  /// **'Gyms'**
  String get gyms;

  /// No description provided for @addGym.
  ///
  /// In en, this message translates to:
  /// **'Add gym'**
  String get addGym;

  /// No description provided for @editGym.
  ///
  /// In en, this message translates to:
  /// **'Edit gym'**
  String get editGym;

  /// No description provided for @nameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get nameEn;

  /// No description provided for @nameAr.
  ///
  /// In en, this message translates to:
  /// **'Name (Arabic)'**
  String get nameAr;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @payoutAed.
  ///
  /// In en, this message translates to:
  /// **'Payout per visit (AED)'**
  String get payoutAed;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumber;

  /// No description provided for @outsideUae.
  ///
  /// In en, this message translates to:
  /// **'The location is outside the UAE'**
  String get outsideUae;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get statusPending;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get statusSuspended;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @suspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspend;

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens (HH:MM)'**
  String get opensAt;

  /// No description provided for @closesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes (HH:MM)'**
  String get closesAt;

  /// No description provided for @hoursNote.
  ///
  /// In en, this message translates to:
  /// **'Applies to every day. Leave empty to keep the current hours.'**
  String get hoursNote;

  /// No description provided for @invalidTime.
  ///
  /// In en, this message translates to:
  /// **'Use HH:MM'**
  String get invalidTime;

  /// No description provided for @noGymsYet.
  ///
  /// In en, this message translates to:
  /// **'No gyms yet.'**
  String get noGymsYet;

  /// No description provided for @noPlan.
  ///
  /// In en, this message translates to:
  /// **'You have no active plan.'**
  String get noPlan;

  /// No description provided for @viewPlans.
  ///
  /// In en, this message translates to:
  /// **'View plans'**
  String get viewPlans;

  /// No description provided for @plansTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plansTitle;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choosePlan;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get currentPlan;

  /// No description provided for @noPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans are available right now.'**
  String get noPlans;

  /// No description provided for @planSummary.
  ///
  /// In en, this message translates to:
  /// **'{visits} visits, valid {days} days'**
  String planSummary(String visits, String days);

  /// No description provided for @vatIncluded.
  ///
  /// In en, this message translates to:
  /// **'Includes 5% VAT'**
  String get vatIncluded;

  /// No description provided for @renewsAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically until you cancel'**
  String get renewsAutomatically;

  /// No description provided for @noAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'Does not renew'**
  String get noAutoRenew;

  /// No description provided for @upgradeNote.
  ///
  /// In en, this message translates to:
  /// **'You pay the full price now. A new term starts and your unused visits carry over.'**
  String get upgradeNote;

  /// No description provided for @continueToPay.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get continueToPay;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @testPayment.
  ///
  /// In en, this message translates to:
  /// **'Test payment'**
  String get testPayment;

  /// No description provided for @testPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'No money moves. This stands in for the payment page.'**
  String get testPaymentNote;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payNow;

  /// No description provided for @declinePayment.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declinePayment;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your plan is active.'**
  String get paymentSuccess;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment was not completed.'**
  String get paymentFailed;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Your plan will activate once the payment is confirmed.'**
  String get paymentPending;

  /// No description provided for @visitsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} visits left'**
  String visitsLeft(String count);

  /// No description provided for @endsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String endsOn(String date);

  /// No description provided for @renewsOn.
  ///
  /// In en, this message translates to:
  /// **'Renews {date}'**
  String renewsOn(String date);

  /// No description provided for @frozenUntil.
  ///
  /// In en, this message translates to:
  /// **'Frozen until {date}'**
  String frozenUntil(String date);

  /// No description provided for @mySubscription.
  ///
  /// In en, this message translates to:
  /// **'My subscription'**
  String get mySubscription;

  /// No description provided for @changePlan.
  ///
  /// In en, this message translates to:
  /// **'Change plan'**
  String get changePlan;

  /// No description provided for @cancelRenewal.
  ///
  /// In en, this message translates to:
  /// **'Cancel renewal'**
  String get cancelRenewal;

  /// No description provided for @cancelRenewalConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your plan stays active until it ends and will not renew.'**
  String get cancelRenewalConfirm;

  /// No description provided for @resumeRenewal.
  ///
  /// In en, this message translates to:
  /// **'Resume renewal'**
  String get resumeRenewal;

  /// No description provided for @freezePlan.
  ///
  /// In en, this message translates to:
  /// **'Freeze plan'**
  String get freezePlan;

  /// No description provided for @freezeNote.
  ///
  /// In en, this message translates to:
  /// **'Once a year, 7 to 30 days. Your end date moves back by the same number of days.'**
  String get freezeNote;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'Days: {count}'**
  String daysCount(String count);

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices;

  /// No description provided for @noInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet.'**
  String get noInvoices;

  /// No description provided for @shareInvoice.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get shareInvoice;

  /// No description provided for @checkInSoon.
  ///
  /// In en, this message translates to:
  /// **'Your QR pass is coming soon.'**
  String get checkInSoon;

  /// No description provided for @errorPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone first.'**
  String get errorPhoneRequired;

  /// No description provided for @errorProfileRequired.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile first.'**
  String get errorProfileRequired;

  /// No description provided for @errorConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Accept the latest terms first.'**
  String get errorConsentRequired;

  /// No description provided for @errorPlanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This plan is no longer available.'**
  String get errorPlanUnavailable;

  /// No description provided for @errorPlanFrozen.
  ///
  /// In en, this message translates to:
  /// **'Your plan is frozen.'**
  String get errorPlanFrozen;

  /// No description provided for @errorAlreadySubscribed.
  ///
  /// In en, this message translates to:
  /// **'You already have this plan.'**
  String get errorAlreadySubscribed;

  /// No description provided for @errorNotUpgrade.
  ///
  /// In en, this message translates to:
  /// **'You can switch to this plan after your current one ends.'**
  String get errorNotUpgrade;

  /// No description provided for @errorFreezeUsed.
  ///
  /// In en, this message translates to:
  /// **'You have already used your freeze this year.'**
  String get errorFreezeUsed;

  /// No description provided for @errorFreezeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This plan cannot be frozen.'**
  String get errorFreezeNotAllowed;

  /// No description provided for @errorNoActivePlan.
  ///
  /// In en, this message translates to:
  /// **'You have no active plan.'**
  String get errorNoActivePlan;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
