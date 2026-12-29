// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'شيف كيت';

  @override
  String get discoverRecipes => 'اكتشف الوصفات';

  @override
  String get findYourNextFavoriteMeal => 'اعثر على وجبتك المفضلة التالية';

  @override
  String get searchRecipesOrChefs => 'ابحث عن وصفات أو طهاة';

  @override
  String get chefs => 'الطهاة';

  @override
  String get hotRecipes => 'وصفات ساخنة';

  @override
  String get seasonalDelights => 'المسرات الموسمية';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String servings(String count) {
    return '$count حصص';
  }

  @override
  String calories(String count) {
    return '$count سعرة حرارية';
  }

  @override
  String recipeDetailsFor(String name) {
    return 'تفاصيل الوصفة لـ $name';
  }

  @override
  String minutes(String count) {
    return '$count دقيقة';
  }

  @override
  String error(String message) {
    return 'خطأ: $message';
  }

  @override
  String get allChefs => 'كل الطهاة';

  @override
  String get superHot => 'رائج جداً';

  @override
  String get total => 'المجموع';

  @override
  String get superHotChefs => 'طهاة رائجون جداً';

  @override
  String get trendingChefsSubtitle => 'أكثر الطهاة رواجاً الآن';

  @override
  String paginationInfo(int currentPage, int totalPages, int chefCount) {
    return 'صفحة $currentPage من $totalPages • $chefCount طهاة';
  }

  @override
  String get recipesStat => 'وصفات';

  @override
  String get trendingStat => 'رائج';

  @override
  String get favoritesStat => 'المفضلة';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterTrending => 'رائج';

  @override
  String get filterTraditional => 'تقليدي';

  @override
  String get filterSoup => 'حساء';

  @override
  String get filterQuick => 'سريع';

  @override
  String get hotBadge => 'ساخن';

  @override
  String get seasonalDelightsTitle => 'المسرات الموسمية';

  @override
  String get freshThisSeason => 'طازج هذا الموسم';

  @override
  String get seasonalDescription => 'اكتشف وصفات مثالية للموسم الحالي';

  @override
  String get seasonSpring => 'الربيع';

  @override
  String get seasonSummer => 'الصيف';

  @override
  String get seasonAutumn => 'الخريف';

  @override
  String get seasonWinter => 'الشتاء';

  @override
  String seasonalRecipesCount(int count, String season) {
    return '$count وصفات $season';
  }

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get noNotifications => 'لا توجد إشعارات بعد';

  @override
  String get notificationNewRecipeTitle => 'تم نشر وصفة جديدة!';

  @override
  String get notificationNewRecipeMessage =>
      'نشر الشيف جوردون وصفة بيف ويلينغتون جديدة';

  @override
  String get notificationRecipeLikedTitle => 'تم الإعجاب بالوصفة';

  @override
  String get notificationRecipeLikedMessage =>
      'أعجبت سارة بوصفة المحجوبة الخاصة بك';

  @override
  String get notificationNewFollowerTitle => 'متابع جديد';

  @override
  String get notificationNewFollowerMessage => 'بدأ الشيف جيمي بمتابعتك';

  @override
  String get notificationCommentTitle => 'تعليق على الوصفة';

  @override
  String get notificationCommentMessage =>
      'علق مايك على وصفة الكسكس الخاصة بك: \"تبدو لذيذة!\"';

  @override
  String get notificationChallengeTitle => 'التحدي الأسبوعي';

  @override
  String get notificationChallengeMessage =>
      'تحدي الطهي الأسبوعي الجديد متاح الآن!';

  @override
  String get notificationSavedTitle => 'تم حفظ الوصفة';

  @override
  String get notificationSavedMessage =>
      'تم حفظ وصفة الطاجين الخاصة بك من قبل 15 شخصًا هذا الأسبوع';

  @override
  String get notificationTrendingTitle => 'وصفة رائجة';

  @override
  String get notificationTrendingMessage => 'وصفة الشوربة الخاصة بك رائجة! 🔥';

  @override
  String get notificationAchievementTitle => 'إنجاز جديد';

  @override
  String get notificationAchievementMessage =>
      'مبروك! لقد فتحت شارة \"ماستر شيف\"';

  @override
  String get notificationRecipeDayTitle => 'وصفة اليوم';

  @override
  String get notificationRecipeDayMessage =>
      'تم عرض البركوكس الخاص بك كوصفة اليوم!';

  @override
  String get notificationIngredientTitle => 'تنبيه المكونات';

  @override
  String get notificationIngredientMessage => 'البابريكا تنفد من مخزونك';

  @override
  String timeMinAgo(int count) {
    return 'منذ $count دقيقة';
  }

  @override
  String timeHourAgo(int count) {
    return 'منذ $count ساعة';
  }

  @override
  String timeHoursAgo(int count) {
    return 'منذ $count ساعات';
  }

  @override
  String timeDayAgo(int count) {
    return 'منذ $count يوم';
  }

  @override
  String timeDaysAgo(int count) {
    return 'منذ $count أيام';
  }

  @override
  String get inventoryTitle => 'مخزون مطبخي';

  @override
  String get inventorySubtitle => 'إدارة المكونات الخاصة بك';

  @override
  String get availableIngredientsTitle => 'المكونات المتاحة';

  @override
  String get availableIngredientsSubtitle => 'عناصر المؤن الحالية الخاصة بك';

  @override
  String availableCount(int count) {
    return '$count متاح';
  }

  @override
  String totalItemsCount(int count) {
    return '$count إجمالي العناصر';
  }

  @override
  String get showLess => 'عرض أقل';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get browseIngredientsTitle => 'تصفح جميع المكونات';

  @override
  String get browseIngredientsSubtitle => 'هل تجد ما تحتاجه؟';

  @override
  String get ingredientTypeAll => 'الكل';

  @override
  String get ingredientTypeProtein => 'بروتين';

  @override
  String get ingredientTypeVegetables => 'خضروات';

  @override
  String get ingredientTypeSpices => 'توابل';

  @override
  String get ingredientTypeFruits => 'فواكه';

  @override
  String get favouritesTitle => 'المفضلة';

  @override
  String get favouritesSubtitle => 'اعثر على وصفاتك المحفوظة';

  @override
  String get noFavouritesYet => 'لا توجد مفضلات بعد';

  @override
  String get noFavouritesMessage => 'استكشف التطبيق واحفظ وصفاتك المفضلة!';

  @override
  String get noSavedItems => 'لا توجد عناصر محفوظة حالياً';

  @override
  String get noMatchingRecipes => 'لا توجد وصفات مطابقة';

  @override
  String get tryDifferentSearch => 'جرب مصطلح بحث مختلف';

  @override
  String get startSavingRecipes => 'ابدأ بحفظ الوصفات لتراها هنا!';

  @override
  String get searchYourRecipes => 'ابحث في وصفاتك...';

  @override
  String get categoriesTitle => 'الفئات';

  @override
  String get searchIngredient => 'ابحث عن مكون...';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileSubtitle => 'إدارة حسابك';

  @override
  String get notLoggedIn => 'غير مسجل الدخول';

  @override
  String get goToLogin => 'الذهاب لتسجيل الدخول';

  @override
  String get errorLoadingProfile => 'خطأ في تحميل الملف الشخصي';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get noProfileData => 'لا توجد بيانات للملف الشخصي';

  @override
  String get recipesCount => 'الوصفات';

  @override
  String get followingCount => 'أتابع';

  @override
  String get followersCount => 'المتابعون';

  @override
  String get chefsCorner => 'ركن الشيف';

  @override
  String get myRecipes => 'وصفاتي';

  @override
  String get general => 'عام';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get security => 'الأمان';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get credits => 'حقوق المحتوى';

  @override
  String get creditsDrawings => 'الرسومات';

  @override
  String get creditsDrawingsBody =>
      'رسومات Open Doodles من إنجاز Pablo Stanley، ملكية عامة (CC0). أعيد تلوينها لـ ChefKit.';

  @override
  String get creditsPhotos => 'صور الأطباق';

  @override
  String get creditsPhotosNote => 'تم قصها وتغيير حجمها لـ ChefKit.';

  @override
  String get openSourceLicences => 'تراخيص المصادر المفتوحة';

  @override
  String get language => 'اللغة';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get english => 'الإنجليزية';

  @override
  String get french => 'الفرنسية';

  @override
  String get arabic => 'العربية';

  @override
  String get securityTitle => 'الأمان';

  @override
  String get accountSecurity => 'أمان الحساب';

  @override
  String get accountSecuritySubtitle =>
      'إدارة كيفية تسجيل الدخول والحفاظ على حماية حسابك.';

  @override
  String get changeEmail => 'تغيير البريد الإلكتروني';

  @override
  String get changeEmailSubtitle =>
      'سنرسل رمزًا مكونًا من ستة أرقام إلى عنوانك الجديد لتأكيد التغيير.';

  @override
  String get newEmailAddress => 'عنوان البريد الإلكتروني الجديد';

  @override
  String get enterOtp => 'أدخل رمز التحقق';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get confirmChange => 'تأكيد التغيير';

  @override
  String get editEmailInput => 'تعديل البريد الإلكتروني';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String get updatePasswordSubtitle =>
      'يجب أن تتضمن كلمة المرور الخاصة بك ثمانية أحرف على الأقل. سنؤكد ذلك برمز يتم إرساله إلى صندوق الوارد الخاص بك.';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get passwordHelperText => 'استخدم 8 أحرف على الأقل';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get editPasswordInputs => 'تعديل كلمة المرور';

  @override
  String get noEmailOnFile => 'لا يوجد بريد إلكتروني مسجل';

  @override
  String get enterNewEmail => 'الرجاء إدخال عنوان بريد إلكتروني جديد.';

  @override
  String get enterValidEmail => 'أدخل عنوان بريد إلكتروني صالح.';

  @override
  String get emailMatchesCurrent =>
      'البريد الإلكتروني الجديد يطابق بريدك الإلكتروني الحالي.';

  @override
  String otpSentTo(String email) {
    return 'تم إرسال رمز التحقق إلى $email. تحقق من صندوق الوارد للمتابعة.';
  }

  @override
  String get enterOtpSent =>
      'أدخل رمز التحقق المرسل إلى بريدك الإلكتروني الجديد.';

  @override
  String get otpLengthError => 'رموز التحقق تتكون من 6 أرقام.';

  @override
  String get emailUpdatedSuccess => 'تم تحديث البريد الإلكتروني بنجاح.';

  @override
  String get completePasswordFields => 'أكمل جميع حقول كلمة المرور.';

  @override
  String get passwordLengthError =>
      'استخدم 8 أحرف على الأقل لكلمة المرور الجديدة.';

  @override
  String get passwordsDoNotMatch =>
      'كلمة المرور الجديدة والتأكيد غير متطابقين.';

  @override
  String get passwordMustDiffer =>
      'يجب أن تختلف كلمة المرور الجديدة عن كلمة المرور الحالية.';

  @override
  String get otpSentEmail =>
      'تم إرسال رمز التحقق إلى بريدك الإلكتروني. أدخله لتأكيد تحديث كلمة المرور.';

  @override
  String get provideOtpAndPassword =>
      'قدم كلاً من رمز التحقق وكلمة المرور الجديدة.';

  @override
  String get passwordUpdatedSuccess =>
      'تم تحديث كلمة المرور بنجاح. استخدم كلمة المرور الجديدة في المرة القادمة التي تقوم فيها بتسجيل الدخول.';

  @override
  String get somethingWentWrong => 'حدث خطأ ما.';

  @override
  String get navDiscovery => 'اكتشاف';

  @override
  String get navInventory => 'المخزون';

  @override
  String get navFavorite => 'المفضلة';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get allSaved => 'كل المحفوظات';

  @override
  String get recipeSingular => 'وصفة';

  @override
  String get recipePlural => 'وصفات';

  @override
  String get loadingAnalyzing => 'تحليل مكوناتك...';

  @override
  String get loadingSearching => 'البحث عن وصفات...';

  @override
  String get loadingMatching => 'مطابقة...';

  @override
  String get loadingFinding => 'إيجاد الوصفات المثالية...';

  @override
  String get findingRecipes => 'البحث عن وصفات';

  @override
  String get recipeResultsTitle => 'نتائج الوصفات';

  @override
  String recipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count وصفات',
      two: 'تم العثور على وصفتين',
      one: 'تم العثور على وصفة واحدة',
      zero: 'لم يتم العثور على وصفات',
    );
    return '$_temp0';
  }

  @override
  String get yourIngredients => 'مكوناتك:';

  @override
  String get yourSelectedIngredients => 'المكونات المختارة:';

  @override
  String get recipesYouCanMake => 'وصفات يمكنك صنعها';

  @override
  String get sortedByMatch => 'مرتبة حسب تطابق المكونات';

  @override
  String get caloriesLabel => 'سعرات';

  @override
  String get servingsLabel => 'حصص';

  @override
  String get ingredients => 'المكونات';

  @override
  String itemsCount(int count) {
    return '$count عناصر';
  }

  @override
  String get instructions => 'التعليمات';

  @override
  String stepsCount(int count) {
    return '$count خطوات';
  }

  @override
  String get personalInfoTitle => 'المعلومات الشخصية';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get bioLabel => 'نبذة';

  @override
  String get storyLabel => 'قصتي';

  @override
  String get specialtiesLabel => 'التخصصات';

  @override
  String get addSpecialtyHint => 'أضف تخصص';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get fullNameEmptyError => 'الاسم الكامل لا يمكن أن يكون فارغاً';

  @override
  String profileUpdateError(String error) {
    return 'فشل تحديث الملف الشخصي: $error';
  }

  @override
  String get profileUpdateSuccess => 'تم تحديث المعلومات الشخصية';

  @override
  String get noRecipesFound => 'لم يتم العثور على وصفات';

  @override
  String get connectionIssue => 'مشكلة في الاتصال';

  @override
  String get connectionIssueMessage =>
      'يرجى التحقق من اتصالك والمحاولة مرة أخرى';

  @override
  String get generateRecipe => 'إنشاء وصفة';

  @override
  String get cookingDuration => 'مدة الطهي';

  @override
  String get availableIngredients => 'المكونات المتاحة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get proceed => 'متابعة';

  @override
  String get loginRequiredTitle => 'تسجيل الدخول مطلوب';

  @override
  String get loginRequiredMessage => 'سجّل أو ادخل لاستخدام هذه الميزة';

  @override
  String get signUp => 'التسجيل';

  @override
  String get loginRequiredFavorites => 'سجّل لحفظ وصفاتك المفضلة';

  @override
  String get loginRequiredFollow => 'سجّل لمتابعة الطهاة';

  @override
  String get guestProfileMessage => 'سجّل لفتح جميع الميزات';

  @override
  String get continueAsGuest => 'تواصل كضيف';

  @override
  String get loginRequiredNotifications => 'سجّل لرؤية إشعاراتك';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get signInSubtitle => 'سجّل الدخول لمتابعة رحلتك في الطهي';

  @override
  String get emailAddress => 'عنوان البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟ ';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get joinUsSubtitle => 'انضم إلينا لبدء الطهي';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get scannerModelTitle => 'مكان الفحص';

  @override
  String get scannerModelOnline => 'عبر الإنترنت (Gemini)';

  @override
  String get scannerModelOnlineDetail =>
      'أدق. يحتاج مفتاحك ويرسل الصورة إلى Google.';

  @override
  String get scannerModelDevice => 'على هذا الهاتف';

  @override
  String get scannerModelDeviceDetail =>
      'خاص ويعمل دون اتصال. يعرف 65 طعامًا ويفوّت الكثير.';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get whatIsYourName => 'ما اسمك؟';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get alreadyHaveAccount => 'هل لديك حساب بالفعل؟ ';

  @override
  String get addIngredient => 'إضافة';

  @override
  String get deleteIngredient => 'حذف';

  @override
  String durationHours(int hours) {
    return '$hours س';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get navCook => 'اطبخ';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get back => 'رجوع';

  @override
  String get offlineRecipesTitle => 'تُعرض الوصفات المحفوظة في التطبيق';

  @override
  String get offlineRecipesMessage =>
      'تعذر الاتصال بخادم ChefKit، لذلك لا يظهر الطهاة ولا الوصفات الجديدة.';

  @override
  String get quickRecipes => 'وصفات سريعة';

  @override
  String get allRecipes => 'كل الوصفات';

  @override
  String get recipesSection => 'الوصفات';

  @override
  String saveRecipe(String name) {
    return 'حفظ $name';
  }

  @override
  String unsaveRecipe(String name) {
    return 'إزالة $name من المفضلة';
  }

  @override
  String get favoriteSyncFailed =>
      'تعذر تحديث المفضلة. تحقق من اتصالك وحاول مجددًا.';

  @override
  String ownedOfTotal(int owned, int total) {
    return 'لديك $owned من $total';
  }

  @override
  String allIngredientsTab(int count) {
    return 'الكل ($count)';
  }

  @override
  String pantryTab(int count) {
    return 'في مطبخي ($count)';
  }

  @override
  String get pantryEmptyTitle => 'مطبخك فارغ حاليًا';

  @override
  String get pantryEmptyMessage =>
      'اضغط على المكونات المتوفرة لديك، وسيستخدمها ChefKit للعثور على وصفات.';

  @override
  String get chooseIngredients => 'اختيار المكونات';

  @override
  String ingredientRemoved(String name) {
    return 'تمت إزالة $name';
  }

  @override
  String get undo => 'تراجع';

  @override
  String addIngredientNamed(String name) {
    return 'إضافة $name';
  }

  @override
  String removeIngredientNamed(String name) {
    return 'إزالة $name';
  }

  @override
  String noResultsFor(String query) {
    return 'لا توجد نتائج لـ \"$query\"';
  }

  @override
  String get ingredientNotFoundHint => 'تحقق من الإملاء أو تصفح كل الفئات.';

  @override
  String get showAll => 'عرض الكل';

  @override
  String get cookTitle => 'ماذا يمكنني أن أطبخ؟';

  @override
  String get timeAvailable => 'الوقت المتاح';

  @override
  String get anyTime => 'أي مدة';

  @override
  String ingredientsToUse(int selected, int total) {
    return 'المكونات المستخدمة ($selected من $total)';
  }

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String get clearAll => 'إلغاء الكل';

  @override
  String get findRecipes => 'ابحث عن وصفات';

  @override
  String get selectIngredientHint => 'اختر مكونًا واحدًا على الأقل.';

  @override
  String comparingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نقارن الوصفات مع مكوناتك ($count)',
      one: 'نقارن الوصفات مع مكوّنك',
    );
    return '$_temp0';
  }

  @override
  String get stillSearching => 'ما زال البحث جاريًا. الخادم بطيء في الرد.';

  @override
  String get noMatchesTitle => 'لا توجد وصفة مناسبة بعد';

  @override
  String get noMatchesMessage => 'امنح وقتًا أطول أو أضف مكونات أخرى.';

  @override
  String get changeSearch => 'تعديل البحث';

  @override
  String withinTime(String time) {
    return 'حتى $time';
  }

  @override
  String get trySearching => 'اقتراحات للبحث';

  @override
  String get cookingTimeFilter => 'الوقت الإجمالي';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get prepTimeLabel => 'التحضير';

  @override
  String get cookTimeLabel => 'الطهي';

  @override
  String get inYourKitchen => 'متوفر في مطبخك';

  @override
  String get notInYourKitchen => 'غير متوفر في مطبخك';

  @override
  String stepsDone(int done, int total) {
    return 'تم $done من $total';
  }

  @override
  String get stepTapHint => 'اضغط على الخطوة عند إتمامها لتتابع تقدمك.';

  @override
  String stepNumber(int number) {
    return 'الخطوة $number';
  }

  @override
  String get skip => 'تخطي';

  @override
  String get next => 'التالي';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get onboardingPantryTitle => 'ابدأ من مطبخك';

  @override
  String get onboardingPantryMessage =>
      'حدّد المكونات المتوفرة لديك في المنزل.';

  @override
  String get onboardingMatchTitle => 'اعثر على وصفة تناسبك';

  @override
  String get onboardingMatchMessage =>
      'حدد الوقت المتاح واعرف المكونات الناقصة.';

  @override
  String get onboardingCookTitle => 'اطبخ خطوة بخطوة';

  @override
  String get onboardingCookMessage => 'ضع علامة على كل خطوة حتى لا تفقد مكانك.';

  @override
  String get signInFailed => 'تعذر تسجيل الدخول. حاول مجددًا بعد قليل.';

  @override
  String get favouritesLoadFailed => 'تعذر تحميل المفضلة';

  @override
  String get otherCategory => 'أخرى';

  @override
  String get scanFridge => 'مسح';

  @override
  String get scannerTitle => 'ماسح الثلاجة';

  @override
  String get scannerPreparing => 'جارٍ تشغيل الكاميرا';

  @override
  String get scannerIntroTitle => 'امسح ثلاجتك';

  @override
  String get scannerIntroMessage =>
      'اختر صورة لثلاجتك. سنضع أسماء على الأطعمة التي نتعرف عليها، وأنت تقرر ما تضيفه.';

  @override
  String get cameraAccessTitle => 'الكاميرا غير مسموح بها';

  @override
  String get cameraAccessMessage =>
      'اسمح باستخدام الكاميرا لتصوير ثلاجتك، أو اختر صورة موجودة لديك.';

  @override
  String get allowCamera => 'السماح بالكاميرا';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get choosePhoto => 'اختيار صورة';

  @override
  String get trySamplePhoto => 'تجربة صورة نموذجية';

  @override
  String get samplePhoto => 'نموذج';

  @override
  String get photos => 'الصور';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get scannerFrameHint => 'ضع رفًا أو رفين داخل الإطار';

  @override
  String get scannerAnalyzing => 'جارٍ البحث عن المكونات';

  @override
  String get scannerAnalyzingHint => 'قد يستغرق ذلك نصف دقيقة.';

  @override
  String get scannerReviewHint => 'أزل التحديد عن أي خطأ. قرّب الصورة بإصبعين.';

  @override
  String get scannerSampleNotice =>
      'صورة نموذجية بأسماء وضعناها يدويًا. لم يتم إجراء أي مسح.';

  @override
  String get scannerSeen => 'تم التعرف عليه';

  @override
  String get scannerCheck => 'غير مؤكد، يرجى التحقق';

  @override
  String get scannerOwned => 'موجود في مطبخك';

  @override
  String get scannerUnknown => 'ليس في قائمتنا. اضغط للاختيار';

  @override
  String get scannerAddedByYou => 'أضفته أنت';

  @override
  String get scannerAddMissing => 'إضافة ما فاتنا';

  @override
  String get scannerRetake => 'صورة جديدة';

  @override
  String get scannerNothingSelected => 'لم يتم تحديد شيء';

  @override
  String get scannerEmptyTitle => 'لم يتم العثور على مكونات';

  @override
  String get scannerEmptyMessage => 'جرّب رفًا واحدًا في كل مرة مع إضاءة أفضل.';

  @override
  String get scannerDoneMessage => 'هل تريد معرفة ما يمكنك طبخه بها؟';

  @override
  String get backToKitchen => 'العودة إلى مطبخي';

  @override
  String get scannerPickTitle => 'ما هو هذا المكون؟';

  @override
  String get scannerFailedTitle => 'لم ينجح المسح';

  @override
  String get scannerErrorNetwork => 'تعذر الوصول إلى الماسح. تحقق من اتصالك.';

  @override
  String get scannerErrorTimeout =>
      'استغرق وقتًا طويلًا. حاول مجددًا أو صوّر رفًا واحدًا.';

  @override
  String get scannerErrorBusy => 'الماسح مشغول. انتظر دقيقة وحاول مجددًا.';

  @override
  String get scannerErrorResponse =>
      'تعذر على الماسح قراءة هذه الصورة. جرّب صورة أخرى.';

  @override
  String get scannerKeyTitle => 'إعداد الماسح';

  @override
  String get scannerKeyMessage =>
      'يحتاج المسح إلى مفتاح Gemini API مجاني من aistudio.google.com. يبقى المفتاح على هذا الهاتف.';

  @override
  String get scannerKeyRejected =>
      'لم تقبل Google هذا المفتاح. تحقق منه وحاول مجددًا.';

  @override
  String get scannerKeyLabel => 'مفتاح Gemini API';

  @override
  String get save => 'حفظ';

  @override
  String get scannerConsentTitle => 'ستغادر صورتك الهاتف';

  @override
  String get scannerConsentMessage =>
      'للتعرف على الطعام، تُرسل الصورة إلى Google Gemini. في الخطة المجانية قد تستخدمها Google لتحسين منتجاتها، لذا تجنب ظهور الأشخاص أو الوثائق.';

  @override
  String get agreeAndScan => 'إرسال الصورة';

  @override
  String scannerFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count مكونًا',
      few: 'تم العثور على $count مكونات',
      two: 'تم العثور على مكونين',
      one: 'تم العثور على مكون واحد',
    );
    return '$_temp0';
  }

  @override
  String scannerAddCount(int count) {
    return 'إضافة $count إلى مطبخي';
  }

  @override
  String scannerDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count مكونًا',
      few: 'تمت إضافة $count مكونات',
      two: 'تمت إضافة مكونين',
      one: 'تمت إضافة مكون واحد',
    );
    return '$_temp0';
  }

  @override
  String scannerChange(String name) {
    return 'تغيير $name';
  }

  @override
  String get chefNotFound => 'هذا الطاهي لم يعد هنا';

  @override
  String get aboutTab => 'نبذة';

  @override
  String get followChef => 'متابعة';

  @override
  String get followingChef => 'تتم المتابعة';

  @override
  String get yourProfile => 'هذا أنت';

  @override
  String get chefHasNoStory => 'لم يكتب هذا الطاهي نبذة عن نفسه بعد.';

  @override
  String get chefHasNoRecipes => 'لم تُنشر أي وصفة بعد';

  @override
  String get notificationsEmptyMessage =>
      'سيظهر هنا المتابعون الجدد والإعجابات بوصفاتك.';

  @override
  String get timeJustNow => 'الآن';

  @override
  String get unreadNotification => 'غير مقروء';

  @override
  String get myRecipesSignIn => 'سجّل الدخول لنشر وصفاتك وإدارتها';

  @override
  String get addRecipe => 'إضافة وصفة';

  @override
  String get editRecipe => 'تعديل الوصفة';

  @override
  String get noOwnRecipesTitle => 'لم تضف أي وصفة بعد';

  @override
  String get noOwnRecipesMessage =>
      'تظهر هنا الوصفات التي تنشرها، ويمكنك تعديلها أو حذفها.';

  @override
  String editRecipeNamed(String name) {
    return 'تعديل $name';
  }

  @override
  String deleteRecipeNamed(String name) {
    return 'حذف $name';
  }

  @override
  String deleteRecipeTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteRecipeMessage =>
      'ستختفي لدى الجميع، ولا يمكن التراجع عن ذلك.';

  @override
  String get recipeActionFailed =>
      'لم تنجح العملية. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get recipeBasics => 'عن الوصفة';

  @override
  String get recipeName => 'اسم الوصفة';

  @override
  String get recipeNameHint => 'كسكسي بالدجاج';

  @override
  String get recipeNameRequired => 'أعط الوصفة اسمًا';

  @override
  String get recipeDescription => 'الوصف';

  @override
  String get recipeDescriptionHint => 'ما الذي يميزها؟';

  @override
  String get recipeDescriptionRequired => 'صف الوصفة في جملة';

  @override
  String get recipePhotoOptional => 'صورة (اختياري)';

  @override
  String get uploadingPhoto => 'جارٍ الرفع';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get photoUploadFailed =>
      'تعذر رفع الصورة. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get recipeTimeAndServings => 'الوقت والحصص';

  @override
  String get prepMinutes => 'التحضير (دقيقة)';

  @override
  String get cookMinutes => 'الطهي (دقيقة)';

  @override
  String get wholeNumberRequired => 'أدخل رقمًا';

  @override
  String get addIngredientRow => 'إضافة مكون';

  @override
  String get ingredientRowHint => 'كوبان من الدقيق';

  @override
  String removeIngredientRow(int number) {
    return 'إزالة المكون $number';
  }

  @override
  String get addStep => 'إضافة خطوة';

  @override
  String get stepHint => 'ما الذي يجب فعله في هذه الخطوة';

  @override
  String removeStep(int number) {
    return 'إزالة الخطوة $number';
  }

  @override
  String get tagsOptional => 'وسوم (اختياري)';

  @override
  String get tagHint => 'نباتي';

  @override
  String get addTag => 'إضافة الوسم';

  @override
  String get ingredientRequired => 'أضف مكونًا واحدًا على الأقل';

  @override
  String get stepRequired => 'أضف خطوة واحدة على الأقل';

  @override
  String get publishRecipe => 'نشر الوصفة';

  @override
  String get recipePublished => 'تم نشر الوصفة';

  @override
  String get recipeUpdated => 'تم حفظ التغييرات';

  @override
  String get discardChangesTitle => 'الخروج دون حفظ؟';

  @override
  String get discardChangesMessage => 'ستفقد ما كتبته.';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get discard => 'خروج';

  @override
  String get verifyEmailTitle => 'تحقق من بريدك';

  @override
  String verifyEmailMessage(String email) {
    return 'أدخل الرمز الذي أرسلناه إلى $email.';
  }

  @override
  String get verificationCode => 'رمز التحقق';

  @override
  String get verifyAction => 'تحقق';

  @override
  String get codeRequired => 'أدخل الرمز الموجود في الرسالة';

  @override
  String get codeRejected =>
      'لم يعمل هذا الرمز. تحقق منه أو اطلب رمزًا جديدًا.';

  @override
  String get emailVerified => 'تم التحقق من البريد. يمكنك تسجيل الدخول الآن.';

  @override
  String get resendCode => 'إرسال رمز جديد';

  @override
  String resendCodeIn(int seconds) {
    return 'رمز جديد بعد $seconds ث';
  }

  @override
  String get codeResent => 'تم إرسال رمز جديد';

  @override
  String get codeResendFailed => 'تعذر إرسال رمز جديد. حاول بعد قليل.';

  @override
  String get emailNotVerified =>
      'لم يتم التحقق من بريدك بعد. أرسلنا رمزًا جديدًا.';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get previousPage => 'الصفحة السابقة';

  @override
  String get nextPage => 'الصفحة التالية';

  @override
  String get startCooking => 'اطبخ دون استعمال اليدين';

  @override
  String get muteSteps => 'إيقاف قراءة الخطوات';

  @override
  String get readStepsAloud => 'قراءة الخطوات بصوت عالٍ';

  @override
  String get listeningHint => 'قل: قدم، ارجع، عاود';

  @override
  String get listeningSoon => 'أقرأ…';

  @override
  String get useVoice => 'استعمل صوتي';

  @override
  String get previousStep => 'السابق';

  @override
  String get nextStep => 'التالي';

  @override
  String get finishCooking => 'إنهاء';

  @override
  String get microphoneUnavailable =>
      'الميكروفون غير متاح. اسمح به من إعدادات الهاتف، أو استعمل الأزرار.';

  @override
  String stepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get makeItYours => 'على ذوقك';

  @override
  String get textSizeTitle => 'حجم الخط';

  @override
  String get textNormal => 'عادي';

  @override
  String get textLarge => 'كبير';

  @override
  String get textVeryLarge => 'كبير جدًا';

  @override
  String get highContrast => 'تباين عالٍ';

  @override
  String get highContrastDetail => 'نص أغمق وحواف أوضح';

  @override
  String get lessMovement => 'حركة أقل';

  @override
  String get lessMovementDetail => 'إيقاف حركة الشاشة';

  @override
  String get timerFlash => 'وميض عند انتهاء المؤقت';

  @override
  String get timerFlashDetail => 'وميض بطيء، مفيد إذا لم تسمع التنبيه';

  @override
  String startTimer(int minutes) {
    return 'شغّل مؤقت $minutes د';
  }

  @override
  String timerRunning(String time) {
    return 'بقي $time. اضغط للإلغاء';
  }

  @override
  String get timerDone => 'انتهى الوقت. اضغط للإيقاف';

  @override
  String orUse(String swap) {
    return 'أو استعمل: $swap';
  }

  @override
  String addToShopping(int count) {
    return 'أضف $count إلى قائمة المشتريات';
  }

  @override
  String get addedToShopping => 'أُضيفت إلى قائمة المشتريات';

  @override
  String get viewList => 'عرض';

  @override
  String get shoppingList => 'قائمة المشتريات';

  @override
  String get shoppingEmptyTitle => 'لا شيء للشراء';

  @override
  String get shoppingEmptyMessage =>
      'يمكنك إضافة المكونات الناقصة من أي وصفة هنا.';

  @override
  String get addByVoice => 'أضف بالصوت';

  @override
  String get stopListening => 'إيقاف الاستماع';

  @override
  String get sayIngredients => 'قل ما عندك، مثل بيض وحليب';

  @override
  String ingredientAdded(String name) {
    return 'تمت إضافة $name';
  }

  @override
  String get levelEasy => 'سهلة';

  @override
  String get levelMedium => 'متوسطة';

  @override
  String get levelTakesCare => 'تحتاج عناية';

  @override
  String get levelLabel => 'المستوى';

  @override
  String get avoidTitle => 'أطعمة تتجنبها';

  @override
  String get avoidDetail =>
      'تُخفى الأطباق التي تذكرها. هذا ليس فحصًا للحساسية، فاقرأ الملصقات.';

  @override
  String get avoidMeat => 'اللحم';

  @override
  String get avoidPoultry => 'الدواجن';

  @override
  String get avoidFish => 'السمك وثمار البحر';

  @override
  String get avoidEggs => 'البيض';

  @override
  String get avoidDairy => 'الألبان';

  @override
  String get avoidNuts => 'المكسرات';

  @override
  String get avoidGluten => 'الغلوتين';

  @override
  String get useSoonTitle => 'اضغط على ما يجب استعماله قريبًا';

  @override
  String get simpleLayout => 'عرض بسيط';

  @override
  String get simpleLayoutDetail => 'الضروري فقط، بصور أكبر';

  @override
  String get expertCook => 'طباخ متمرس';

  @override
  String get expertCookDetail => 'إخفاء معاني الكلمات أثناء الطبخ';

  @override
  String get waveControl => 'التحكم بالإشارة';

  @override
  String get waveControlDetail =>
      'أثناء الطبخ، مرر يدك أمام الكاميرا الأمامية للخطوة التالية';

  @override
  String get waveOn => 'مرر يدك أمام الكاميرا للخطوة التالية';

  @override
  String get waveUnavailable => 'الكاميرا غير متاحة للتحكم بالإشارة.';

  @override
  String get askChefKit => 'اسأل ChefKit';

  @override
  String get askHint => 'اسأل عن هذا الطبق';

  @override
  String get askSend => 'إرسال';

  @override
  String get askPrivacy =>
      'يُرسل سؤالك وهذه الوصفة إلى خادم ChefKit الذي يستعين بخدمة الذكاء الاصطناعي Groq. قد تخطئ الأجوبة، فتحقق مما يخص الحساسية وسلامة الغذاء.';

  @override
  String get askFailed => 'لم يصل جواب. حاول مجددًا.';

  @override
  String get askOffline =>
      'تعذّر الاتصال بـ ChefKit. تحقق من الإنترنت ثم حاول مجددًا.';

  @override
  String get askUnavailable => 'مساعد الطبخ غير متاح حاليًا.';

  @override
  String get askBusy => 'الأسئلة كثيرة الآن. انتظر قليلًا ثم حاول مجددًا.';

  @override
  String get askRetry => 'إعادة المحاولة';

  @override
  String get askThinking => 'في انتظار الجواب';

  @override
  String get askSpeak => 'اسأل بصوتك';

  @override
  String get askStopListening => 'أوقف الاستماع';

  @override
  String get askStopReading => 'أوقف قراءة الجواب';

  @override
  String get askMicUnavailable =>
      'الميكروفون غير متاح. اسمح به من إعدادات الهاتف، أو اكتب سؤالك.';

  @override
  String get heroTitle => 'اطبخ مثل الشيف المحترف';

  @override
  String get heroText => 'اختر ما لديك، وسيجد ChefKit الطبق ثم يطبخه معك.';

  @override
  String get heroAction => 'اعثر على طبقي';

  @override
  String get recommendedChefs => 'طهاة نوصي بهم';

  @override
  String get searchChefs => 'ابحث عن طاهٍ';

  @override
  String get noChefsYet => 'لا يوجد طهاة بعد';

  @override
  String get moreRecipes => 'اكتشف المزيد';

  @override
  String get endOfRecipes => 'لقد شاهدت كل الوصفات';

  @override
  String get categoryBreakfast => 'فطور الصباح';

  @override
  String get categoryChicken => 'دجاج';

  @override
  String get categoryVegetables => 'خضروات';

  @override
  String get categoryDesserts => 'حلويات';

  @override
  String get categoryBreads => 'خبز';

  @override
  String get categoryHealthy => 'أكل صحي';

  @override
  String get categoryAlgerian => 'أطباق جزائرية';

  @override
  String get categoryAsian => 'أطباق آسيوية';

  @override
  String get todaysPick => 'اختيار اليوم';

  @override
  String get tipOfTheDay => 'نصيحة اليوم';

  @override
  String get surpriseMe => 'فاجئني';

  @override
  String get surpriseMeHint => 'افتح وصفة مختارة عشوائيًا';

  @override
  String get tipSalt => 'أضف الملح إلى ماء المعكرونة حتى يصبح طعمه كحساء خفيف.';

  @override
  String get tipRest => 'اترك اللحم يرتاح بضع دقائق قبل تقطيعه ليبقى طريًا.';

  @override
  String get tipHotPan => 'سخّن المقلاة قبل وضع الطعام لتحصل على قشرة ذهبية.';

  @override
  String get tipRead => 'اقرأ الوصفة كاملة مرة واحدة قبل أن تبدأ الطبخ.';

  @override
  String get tipHerbs => 'أضف الأعشاب الطرية في النهاية لتحتفظ بنكهتها.';
}
