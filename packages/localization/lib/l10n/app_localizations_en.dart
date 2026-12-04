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
  String get homeEmpty => 'Your plan and visits will appear here.';

  @override
  String get exploreEmpty => 'Gym search is coming soon.';

  @override
  String get checkInEmpty => 'You need a plan to check in.';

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
  String get scannerEmpty => 'Scanning is not available yet.';

  @override
  String get portalAdmin => 'Platform admin';

  @override
  String get portalManager => 'Gym manager';

  @override
  String get portalCompany => 'Company admin';

  @override
  String get portalEmpty => 'Nothing here yet.';
}
