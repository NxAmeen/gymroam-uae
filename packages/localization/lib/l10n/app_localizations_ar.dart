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
  String get portalAdmin => 'إدارة المنصة';

  @override
  String get portalManager => 'مدير الصالة';

  @override
  String get portalCompany => 'مدير الشركة';

  @override
  String get portalEmpty => 'لا يوجد شيء هنا بعد.';

  @override
  String get searchHint => 'ابحث بالمدينة أو المنطقة أو اسم الصالة';

  @override
  String get nearMe => 'بالقرب مني';

  @override
  String get openNow => 'مفتوح الآن';

  @override
  String get womenOnly => 'للسيدات';

  @override
  String get filters => 'عوامل التصفية';

  @override
  String get clearFilters => 'مسح التصفية';

  @override
  String get apply => 'تطبيق';

  @override
  String get emirate => 'الإمارة';

  @override
  String get all => 'الكل';

  @override
  String get tier => 'الفئة';

  @override
  String get tierStandard => 'عادية';

  @override
  String get tierPremium => 'مميزة';

  @override
  String get amenities => 'المرافق';

  @override
  String get abuDhabi => 'أبوظبي';

  @override
  String get dubai => 'دبي';

  @override
  String get sharjah => 'الشارقة';

  @override
  String get ajman => 'عجمان';

  @override
  String get ummAlQuwain => 'أم القيوين';

  @override
  String get rasAlKhaimah => 'رأس الخيمة';

  @override
  String get fujairah => 'الفجيرة';

  @override
  String get amenityWeights => 'أوزان';

  @override
  String get amenityCardio => 'أجهزة القلب';

  @override
  String get amenityClasses => 'حصص جماعية';

  @override
  String get amenityShowers => 'دشات';

  @override
  String get amenityParking => 'مواقف سيارات';

  @override
  String get amenityPool => 'مسبح';

  @override
  String get amenitySauna => 'ساونا';

  @override
  String get amenityPrayerRoom => 'مصلى';

  @override
  String get listView => 'قائمة';

  @override
  String get mapView => 'خريطة';

  @override
  String get mapNotConfigured => 'لم يتم إعداد الخريطة بعد. استخدم القائمة.';

  @override
  String get noGymsMatch => 'لا توجد صالات تطابق بحثك.';

  @override
  String get noGymsNearby => 'لا توجد صالات ضمن النطاق.';

  @override
  String get widerRadius => 'ابحث في نطاق أوسع';

  @override
  String get locationDenied => 'الموقع غير مفعّل. ابحث بالمدينة أو المنطقة.';

  @override
  String get open => 'مفتوح';

  @override
  String get closed => 'مغلق';

  @override
  String distanceKm(String km) {
    return '$km كم';
  }

  @override
  String get oneVisit => 'زيارة واحدة';

  @override
  String get twoVisits => 'زيارتان';

  @override
  String get hours => 'ساعات العمل';

  @override
  String get allDay => 'مفتوح 24 ساعة';

  @override
  String get rules => 'القواعد';

  @override
  String get ruleWomenGym => 'للسيدات فقط';

  @override
  String get ruleWomen => 'ساعات للسيدات فقط';

  @override
  String get ruleMen => 'ساعات للرجال فقط';

  @override
  String get ruleBlackout => 'لا تُقبل زيارات الاشتراك';

  @override
  String get ruleCapacity => 'أماكن محدودة كل ساعة';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get directions => 'الاتجاهات';

  @override
  String get saveGym => 'حفظ الصالة';

  @override
  String get removeGym => 'إزالة من المحفوظات';

  @override
  String get gyms => 'الصالات';

  @override
  String get addGym => 'إضافة صالة';

  @override
  String get editGym => 'تعديل الصالة';

  @override
  String get nameEn => 'الاسم (بالإنجليزية)';

  @override
  String get nameAr => 'الاسم (بالعربية)';

  @override
  String get city => 'المدينة';

  @override
  String get area => 'المنطقة';

  @override
  String get latitude => 'خط العرض';

  @override
  String get longitude => 'خط الطول';

  @override
  String get payoutAed => 'المبلغ لكل زيارة (درهم)';

  @override
  String get invalidNumber => 'أدخل رقمًا صحيحًا';

  @override
  String get outsideUae => 'الموقع خارج دولة الإمارات';

  @override
  String get statusPending => 'بانتظار الموافقة';

  @override
  String get statusActive => 'نشطة';

  @override
  String get statusSuspended => 'موقوفة';

  @override
  String get approve => 'موافقة';

  @override
  String get suspend => 'إيقاف';

  @override
  String get opensAt => 'يفتح (س:د)';

  @override
  String get closesAt => 'يغلق (س:د)';

  @override
  String get hoursNote =>
      'تُطبّق على كل الأيام. اتركها فارغة للإبقاء على الساعات الحالية.';

  @override
  String get invalidTime => 'استخدم الصيغة س:د';

  @override
  String get noGymsYet => 'لا توجد صالات بعد.';

  @override
  String get noPlan => 'لا توجد لديك خطة فعّالة.';

  @override
  String get viewPlans => 'عرض الخطط';

  @override
  String get plansTitle => 'الخطط';

  @override
  String get choosePlan => 'اختيار';

  @override
  String get currentPlan => 'خطتك الحالية';

  @override
  String get noPlans => 'لا توجد خطط متاحة حاليًا.';

  @override
  String planSummary(String visits, String days) {
    return 'عدد الزيارات: $visits، مدة الصلاحية بالأيام: $days';
  }

  @override
  String get vatIncluded => 'يشمل ضريبة القيمة المضافة 5%';

  @override
  String get renewsAutomatically => 'تتجدد تلقائيًا حتى تلغيها';

  @override
  String get noAutoRenew => 'لا تتجدد تلقائيًا';

  @override
  String get upgradeNote =>
      'تدفع السعر كاملًا الآن. تبدأ مدة جديدة وتُنقل زياراتك غير المستخدمة.';

  @override
  String get continueToPay => 'المتابعة إلى الدفع';

  @override
  String get cancel => 'إلغاء';

  @override
  String get testPayment => 'دفعة تجريبية';

  @override
  String get testPaymentNote =>
      'لا يتم تحويل أي مبلغ. هذه بديلة عن صفحة الدفع.';

  @override
  String get payNow => 'ادفع';

  @override
  String get declinePayment => 'رفض';

  @override
  String get paymentSuccess => 'خطتك مفعّلة الآن.';

  @override
  String get paymentFailed => 'لم تكتمل عملية الدفع.';

  @override
  String get paymentPending => 'ستُفعَّل خطتك بعد تأكيد الدفع.';

  @override
  String visitsLeft(String count) {
    return 'الزيارات المتبقية: $count';
  }

  @override
  String endsOn(String date) {
    return 'تنتهي في $date';
  }

  @override
  String renewsOn(String date) {
    return 'تتجدد في $date';
  }

  @override
  String frozenUntil(String date) {
    return 'مجمّدة حتى $date';
  }

  @override
  String get mySubscription => 'اشتراكي';

  @override
  String get changePlan => 'تغيير الخطة';

  @override
  String get cancelRenewal => 'إلغاء التجديد';

  @override
  String get cancelRenewalConfirm => 'تبقى خطتك فعّالة حتى نهايتها ولن تتجدد.';

  @override
  String get resumeRenewal => 'استئناف التجديد';

  @override
  String get freezePlan => 'تجميد الخطة';

  @override
  String get freezeNote =>
      'مرة في السنة، من 7 إلى 30 يومًا. يتأخر تاريخ الانتهاء بالعدد نفسه من الأيام.';

  @override
  String daysCount(String count) {
    return 'عدد الأيام: $count';
  }

  @override
  String get confirm => 'تأكيد';

  @override
  String get invoices => 'الفواتير';

  @override
  String get noInvoices => 'لا توجد فواتير بعد.';

  @override
  String get shareInvoice => 'مشاركة PDF';

  @override
  String get errorPhoneRequired => 'أكّد رقم هاتفك أولًا.';

  @override
  String get errorProfileRequired => 'أكمل ملفك الشخصي أولًا.';

  @override
  String get errorConsentRequired => 'وافق على أحدث الشروط أولًا.';

  @override
  String get errorPlanUnavailable => 'لم تعد هذه الخطة متاحة.';

  @override
  String get errorPlanFrozen => 'خطتك مجمّدة.';

  @override
  String get errorAlreadySubscribed => 'لديك هذه الخطة بالفعل.';

  @override
  String get errorNotUpgrade =>
      'يمكنك التبديل إلى هذه الخطة بعد انتهاء خطتك الحالية.';

  @override
  String get errorFreezeUsed => 'لقد استخدمت التجميد هذا العام.';

  @override
  String get errorFreezeNotAllowed => 'لا يمكن تجميد هذه الخطة.';

  @override
  String get errorNoActivePlan => 'لا توجد لديك خطة فعّالة.';

  @override
  String get reasonTokenUsed => 'تم استخدام هذا الرمز من قبل.';

  @override
  String get reasonTokenExpired => 'انتهت صلاحية الرمز. اطلب رمزًا جديدًا.';

  @override
  String get reasonTokenInvalid => 'هذا ليس رمز GymRoam.';

  @override
  String get reasonWrongDevice => 'هذه البطاقة مرتبطة بهاتف آخر.';

  @override
  String get reasonNoPlan => 'لا توجد باقة فعّالة.';

  @override
  String get reasonPlanFrozen => 'الباقة مجمّدة.';

  @override
  String get reasonNotEnoughVisits => 'عدد الزيارات المتبقية لا يكفي.';

  @override
  String get reasonDailyLimit => 'تم بلوغ الحد اليومي لتسجيل الدخول.';

  @override
  String get reasonGymLimit => 'تم بلوغ حد هذا النادي خلال 30 يومًا.';

  @override
  String get reasonGymInactive => 'هذا النادي غير نشط.';

  @override
  String get reasonBlackout => 'لا تُقبل زيارات البطاقة في هذا الوقت.';

  @override
  String get reasonCapacityFull => 'اكتملت سعة البطاقة لهذه الساعة.';

  @override
  String get reasonWomenOnly => 'هذا الوقت للسيدات فقط.';

  @override
  String get reasonMenOnly => 'هذا الوقت للرجال فقط.';

  @override
  String get reasonTooFar => 'هاتف العضو ليس في النادي.';

  @override
  String get reasonStaffNotAssigned => 'لست معيّنًا في هذا النادي.';

  @override
  String get reasonPendingExpired => 'انتهت مهلة التأكيد. امسح مرة أخرى.';

  @override
  String get reasonStaffDeclined => 'تم رفض تسجيل الدخول.';

  @override
  String get reasonAlreadyDecided => 'تمت معالجة هذا الطلب من قبل.';

  @override
  String get reasonRequestExpired => 'انتهت صلاحية هذا الطلب.';

  @override
  String get reasonMemberNotFound => 'لا يوجد عضو بهذا الرقم.';

  @override
  String get reasonRateLimited => 'محاولات كثيرة. انتظر قليلًا.';

  @override
  String get reasonPhotoRequired => 'أضف صورة شخصية قبل تسجيل الدخول.';

  @override
  String get reasonDeviceCooldown => 'غيّرت الهاتف مؤخرًا. حاول لاحقًا.';

  @override
  String get qrHint => 'أظهر هذا الرمز في الاستقبال. يتجدد تلقائيًا.';

  @override
  String get useThisPhone => 'استخدم هذا الهاتف';

  @override
  String get visitHistory => 'سجل الزيارات';

  @override
  String get noVisits => 'لا توجد زيارات بعد.';

  @override
  String get visitAccepted => 'مقبولة';

  @override
  String manualRequestAsk(String gym) {
    return 'هل زرت $gym؟';
  }

  @override
  String get yesIVisited => 'نعم، زرته';

  @override
  String get noIDidNot => 'لا';

  @override
  String get scanCode => 'امسح رمز العضو';

  @override
  String get checkPhoto => 'تأكد من مطابقة الصورة للشخص.';

  @override
  String get acceptVisit => 'قبول';

  @override
  String get declineVisit => 'رفض';

  @override
  String get noLocationConfirm =>
      'لا يوجد موقع من هاتف العضو. أؤكد أن العضو موجود هنا.';

  @override
  String get checkinAccepted => 'تم تسجيل الدخول';

  @override
  String get checkinRefused => 'غير مقبول';

  @override
  String get scanNext => 'العضو التالي';

  @override
  String get todaysVisits => 'زيارات اليوم';

  @override
  String get manualRequest => 'العضو بلا إنترنت';

  @override
  String get memberPhone => 'رقم هاتف العضو';

  @override
  String get manualRequestSent =>
      'تم إرسال الطلب. يؤكده العضو في التطبيق خلال 24 ساعة.';

  @override
  String get reportIssue => 'الإبلاغ عن مشكلة';

  @override
  String get reportSent => 'تم إرسال البلاغ.';

  @override
  String get send => 'إرسال';

  @override
  String get noGymAssigned => 'لا يوجد نادٍ معيّن لحسابك.';

  @override
  String get members => 'الأعضاء';

  @override
  String get payments => 'المدفوعات';

  @override
  String get payouts => 'مستحقات النوادي';

  @override
  String get plansAdmin => 'الباقات';

  @override
  String get fraudFlags => 'تنبيهات الاحتيال';

  @override
  String get ticketsTitle => 'طلبات الدعم';

  @override
  String get auditLog => 'سجل التدقيق';

  @override
  String get dashboard => 'لوحة المعلومات';

  @override
  String get gymProfile => 'النادي والقواعد';

  @override
  String get staffTitle => 'الموظفون';

  @override
  String get visitsTitle => 'الزيارات';

  @override
  String get nothingHere => 'لا يوجد شيء بعد.';

  @override
  String get searchMembers => 'ابحث بالاسم أو الهاتف';

  @override
  String get resetDevice => 'إعادة ضبط الهاتف';

  @override
  String get refundAction => 'استرداد';

  @override
  String get amountAed => 'المبلغ (درهم)';

  @override
  String get runPayouts => 'احتساب شهر';

  @override
  String get monthField => 'الشهر (YYYY-MM)';

  @override
  String get approvePayout => 'اعتماد الكشف';

  @override
  String get markPaid => 'تعليم كمدفوع';

  @override
  String get viewStatement => 'عرض الكشف';

  @override
  String get copyCsv => 'نسخ بصيغة CSV';

  @override
  String get copied => 'تم النسخ.';

  @override
  String get editAction => 'تعديل';

  @override
  String get priceAed => 'السعر (درهم)';

  @override
  String get visitsCount => 'عدد الزيارات';

  @override
  String get activate => 'تفعيل';

  @override
  String get deactivate => 'إيقاف';

  @override
  String get resolve => 'تمت المعالجة';

  @override
  String get startTicket => 'بدء المعالجة';

  @override
  String get closeTicket => 'إغلاق الطلب';

  @override
  String get done => 'تم.';

  @override
  String get todayCount => 'زيارات اليوم';

  @override
  String get monthCount => 'زيارات هذا الشهر';

  @override
  String get monthEarned => 'المستحق هذا الشهر';

  @override
  String get openingDaily => 'ساعات العمل (يوميًا)';

  @override
  String get addBlackout => 'حظر تاريخ';

  @override
  String get addCapacity => 'السعة في الساعة';

  @override
  String get addWomenSlot => 'ساعات للسيدات';

  @override
  String get addMenSlot => 'ساعات للرجال';

  @override
  String get dateField => 'التاريخ (YYYY-MM-DD)';

  @override
  String get capacityField => 'عمليات الدخول في الساعة';

  @override
  String get removeAction => 'إزالة';

  @override
  String get addStaffAction => 'إضافة موظف';

  @override
  String get support => 'المساعدة والدعم';

  @override
  String get newTicket => 'رسالة جديدة';

  @override
  String get reportRefused => 'مُنعت من الدخول';

  @override
  String get describeProblem => 'ماذا حدث؟';

  @override
  String get noTickets => 'لا توجد رسائل بعد.';

  @override
  String get ticketOpen => 'مفتوح';

  @override
  String get ticketInProgress => 'قيد المعالجة';

  @override
  String get ticketClosed => 'مغلق';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteWarning =>
      'لا يمكن التراجع عن هذا. تنتهي باقتك الآن وتُفقد الزيارات غير المستخدمة. تُمحى بياناتك الشخصية. تُحفظ سجلات الدفع والزيارات حسب متطلبات القانون.';

  @override
  String get deletePermanently => 'حذف نهائي';

  @override
  String get errorBadStatus => 'الكشف غير جاهز لهذه الخطوة.';

  @override
  String get errorPeriodOpen => 'لم ينتهِ ذلك الشهر بعد.';

  @override
  String get errorLastAdmin => 'لا يمكن حذف المسؤول الوحيد.';

  @override
  String get lockedFields => 'تواصل مع الدعم لتغيير تاريخ الميلاد أو الجنس.';

  @override
  String get correctIdentity => 'تصحيح الجنس وتاريخ الميلاد';

  @override
  String get genderCode => 'الجنس (female أو male)';

  @override
  String get mapAttribution => '© مساهمو OpenStreetMap';

  @override
  String get findGym => 'ابحث عن نادٍ';

  @override
  String get orContinueWith => 'أو تابع باستخدام';

  @override
  String get welcomeBack => 'أهلاً بعودتك';

  @override
  String get signInSubtitle => 'تمرّن في نوادٍ في أنحاء الإمارات ببطاقة واحدة.';

  @override
  String get planInactive => 'غير نشطة';

  @override
  String userRole(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'member': 'عضو',
      'gym_staff': 'موظف النادي',
      'gym_manager': 'مدير النادي',
      'company_admin': 'مسؤول الشركة',
      'platform_admin': 'مسؤول المنصة',
      'other': '$role',
    });
    return '$_temp0';
  }
}
