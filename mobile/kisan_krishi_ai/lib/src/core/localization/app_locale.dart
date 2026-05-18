import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

class AppLocale {
  static const tamil = Locale('ta', 'IN');
  static const english = Locale('en');
  static const hindi = Locale('hi', 'IN');

  static const supportedLocales = <Locale>[tamil, english, hindi];
  static const prefKey = 'pref_locale';
}

final appLocaleProvider =
    StateNotifierProvider<AppLocaleController, Locale?>((ref) {
  final prefs = Hive.box<String>('prefs');
  return AppLocaleController(prefs);
});

class AppLocaleController extends StateNotifier<Locale?> {
  AppLocaleController(this._prefs)
      : super(_decode(_prefs.get(AppLocale.prefKey)) ?? AppLocale.tamil);

  final Box<String> _prefs;

  void setLocale(Locale? locale) {
    state = locale;
    if (locale == null) {
      _prefs.delete(AppLocale.prefKey);
      return;
    }
    _prefs.put(AppLocale.prefKey, _encode(locale));
  }

  static String _encode(Locale l) => '${l.languageCode}_${l.countryCode ?? ''}';

  static Locale? _decode(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final parts = v.split('_');
    if (parts.isEmpty) return null;
    final language = parts.first;
    final country = parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null;
    return Locale(language, country);
  }
}

