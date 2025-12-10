// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'إدارة المستخدمين';

  @override
  String get blocked => 'محظور';

  @override
  String get unblocked => 'غير محظور';

  @override
  String get searchUsers => 'البحث عن المستخدمين...';

  @override
  String get noUsersFound => 'لا يوجد مستخدمين';

  @override
  String get age => 'العمر';

  @override
  String get years => 'سنة';

  @override
  String get blockUser => 'حظر المستخدم';

  @override
  String get unblockUser => 'إلغاء الحظر';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get error => 'خطأ في تحميل البيانات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get language => 'اللغة';

  @override
  String get previous => 'السابق';

  @override
  String get next => 'التالي';

  @override
  String pageOf(int current, int total) {
    return 'صفحة $current من $total';
  }

  @override
  String get userBlockedSuccess => 'تم حظر المستخدم بنجاح';

  @override
  String get userUnblockedSuccess => 'تم إلغاء حظر المستخدم بنجاح';

  @override
  String get editUser => 'تعديل المستخدم';

  @override
  String get deleteUser => 'حذف المستخدم';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get name => 'الاسم';

  @override
  String get photoUrl => 'رابط الصورة';

  @override
  String get userUpdatedSuccess => 'تم تحديث المستخدم بنجاح';

  @override
  String get userDeletedSuccess => 'تم حذف المستخدم بنجاح';

  @override
  String get confirmDelete => 'هل أنت متأكد من حذف هذا المستخدم؟';

  @override
  String get confirmDeleteTitle => 'حذف المستخدم';

  @override
  String get addUser => 'إضافة مستخدم';

  @override
  String get addNewUser => 'إضافة مستخدم جديد';

  @override
  String get userCreatedSuccess => 'تم إنشاء المستخدم بنجاح';
}
