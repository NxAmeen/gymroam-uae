// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'GymRoam UAE';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get offlineTitle => 'أنت غير متصل بالإنترنت';

  @override
  String get offlineBody => 'تحقق من اتصالك ثم حاول مرة أخرى.';

  @override
  String get errorNetwork => 'لا يوجد اتصال. حاول مرة أخرى.';

  @override
  String get errorAuth => 'تعذّر تسجيل الدخول. تحقق من بياناتك.';

  @override
  String get errorValidation => 'تحقق من البيانات المدخلة.';

  @override
  String get errorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get setupTitle => 'الإعداد مطلوب';

  @override
  String get setupBody =>
      'أضف رابط Supabase والمفتاح العام إلى ملف .env ثم شغّل التطبيق مرة أخرى.';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordTooShort => 'استخدم 8 أحرف على الأقل';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get checkEmail => 'تحقق من بريدك الإلكتروني لتأكيد حسابك.';

  @override
  String get continueWithPhone => 'المتابعة برقم الهاتف';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get continueWithApple => 'المتابعة باستخدام Apple';

  @override
  String get phoneTitle => 'تأكيد رقم هاتفك';

  @override
  String get phoneNumber => 'رقم الهاتف المحمول';

  @override
  String get invalidPhone => 'استخدم الصيغة الدولية، مثل ‎+9715XXXXXXXX';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get code => 'الرمز المكوّن من 6 أرقام';

  @override
  String get verify => 'تأكيد';

  @override
  String get profileSetupTitle => 'بياناتك';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String get mustBeAdult => 'يجب أن يكون عمرك 18 عامًا أو أكثر.';

  @override
  String get gender => 'الجنس';

  @override
  String get female => 'أنثى';

  @override
  String get male => 'ذكر';

  @override
  String get emergencyName => 'اسم جهة الاتصال للطوارئ';

  @override
  String get emergencyPhone => 'رقم جهة الاتصال للطوارئ';

  @override
  String get required => 'مطلوب';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get photoNote =>
      'يقارن الموظفون هذه الصورة عند الاستقبال. تحتاج إليها قبل أول تسجيل دخول.';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get waiverTitle => 'الشروط وإقرار المسؤولية';

  @override
  String get waiverPlaceholder =>
      'نص مؤقت. يجب أن يقدّم محامٍ الشروط وإشعار الخصوصية وإقرار المسؤولية قبل الإطلاق.';

  @override
  String get acceptTerms => 'أوافق على الشروط وإشعار الخصوصية وإقرار المسؤولية';

  @override
  String get accept => 'الموافقة والمتابعة';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabExplore => 'استكشاف';

  @override
  String get tabCheckIn => 'تسجيل الدخول';

  @override
  String get tabTrips => 'الرحلات';

  @override
  String get tabProfile => 'الملف الشخصي';

  @override
  String get homeEmpty => 'ستظهر خطتك وزياراتك هنا.';

  @override
  String get exploreEmpty => 'البحث عن الصالات قادم قريبًا.';

  @override
  String get checkInEmpty => 'تحتاج إلى خطة لتسجيل الدخول.';

  @override
  String get tripsEmpty => 'لا توجد صالات محفوظة بعد.';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get noAccessTitle => 'لا تملك صلاحية الوصول';

  @override
  String get noAccessBody => 'لا يمكن لهذا الحساب استخدام هذا التطبيق.';

  @override
  String get scannerTitle => 'الاستقبال';

  @override
  String get scannerEmpty => 'المسح غير متاح بعد.';

  @override
  String get portalAdmin => 'إدارة المنصة';

  @override
  String get portalManager => 'مدير الصالة';

  @override
  String get portalCompany => 'مدير الشركة';

  @override
  String get portalEmpty => 'لا يوجد شيء هنا بعد.';
}
