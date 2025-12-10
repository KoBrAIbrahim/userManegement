import 'package:flutter/material.dart';

/// Provider for managing app locale (language)
class LocaleProvider with ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  bool get isArabic => _locale.languageCode == 'ar';

  bool get isEnglish => _locale.languageCode == 'en';

  /// Set locale
  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  /// Toggle between Arabic and English
  void toggleLocale() {
    _locale = _locale.languageCode == 'en' 
        ? const Locale('ar') 
        : const Locale('en');
    notifyListeners();
  }

  /// Set to Arabic
  void setArabic() {
    setLocale(const Locale('ar'));
  }

  /// Set to English
  void setEnglish() {
    setLocale(const Locale('en'));
  }
}
