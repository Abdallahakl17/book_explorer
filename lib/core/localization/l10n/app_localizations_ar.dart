// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مستكشف الكتب';

  @override
  String get searchHint => 'ابحث بالعنوان أو باسم المؤلف';

  @override
  String get searchAction => 'بحث';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get introTitle => 'لاقي كتابك الجاي';

  @override
  String get introMessage =>
      'ابحث في كتالوج Open Library بعنوان الكتاب أو اسم المؤلف. كل نتيجة بتفتح بغلاف الكتاب وسنة النشر ووصفه.';

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتين',
      one: 'نتيجة واحدة',
      zero: 'مفيش نتائج',
    );
    return '$_temp0';
  }

  @override
  String get noResultsTitle => 'مفيش كتب بالاسم ده';

  @override
  String get noResultsMessage => 'جرّب عنوان تاني، أو ابحث باسم المؤلف.';

  @override
  String get errorTitle => 'حصلت مشكلة';

  @override
  String get errorNetwork =>
      'يبدو إنك مش متصل بالإنترنت. اتأكد من الاتصال وجرّب تاني.';

  @override
  String get errorTimeout => 'السيرفر اتأخر في الرد. جرّب تاني.';

  @override
  String get errorServer => 'الكتالوج فيه مشكلة دلوقتي. جرّب تاني.';

  @override
  String get errorNotFound => 'الكتاب ده مش موجود.';

  @override
  String get errorInvalidQuery => 'اكتب حرفين على الأقل علشان تبحث.';

  @override
  String get errorCache => 'مقدرناش نقرا النتائج المحفوظة.';

  @override
  String get errorParse => 'الكتالوج رجّع بيانات مش مفهومة.';

  @override
  String get errorUnexpected => 'حصل حاجة مش متوقعة. جرّب تاني.';

  @override
  String get retry => 'جرّب تاني';

  @override
  String get offlineNotice => 'بتشوف نتائج محفوظة. إنت مش متصل بالإنترنت.';

  @override
  String get aboutBook => 'عن الكتاب';

  @override
  String get noDescription => 'مفيش وصف متاح للكتاب ده لحد الآن.';

  @override
  String get subjects => 'المواضيع';

  @override
  String firstPublished(String year) {
    return 'أول نشر سنة $year';
  }

  @override
  String editionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طبعة',
      many: '$count طبعة',
      few: '$count طبعات',
      two: 'طبعتين',
      one: 'طبعة واحدة',
      zero: 'مفيش طبعات مسجلة',
    );
    return '$_temp0';
  }

  @override
  String ratingValue(String rating) {
    return '$rating من 5';
  }

  @override
  String ratingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييم',
      few: '$count تقييمات',
      two: 'تقييمين',
      one: 'تقييم واحد',
      zero: 'مفيش تقييمات',
    );
    return '$_temp0';
  }

  @override
  String byAuthor(String authors) {
    return 'لـ $authors';
  }

  @override
  String get unknownAuthor => 'المؤلف غير معروف';

  @override
  String get loadMoreError => 'مقدرناش نجيب نتائج أكتر.';

  @override
  String get language => 'اللغة';

  @override
  String get chooseLanguage => 'اختر اللغة';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get cancel => 'إلغاء';
}
