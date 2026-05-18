import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

import 'app_colors.dart';

final themeModeProvider =
    StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  final prefs = Hive.box<String>('prefs');
  return ThemeModeController(prefs);
});

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._prefs) : super(_load(_prefs));

  final Box<String> _prefs;
  static const _prefKey = 'pref_theme_mode';

  void setMode(ThemeMode mode) {
    state = mode;
    _prefs.put(_prefKey, mode.name);
  }

  static ThemeMode _load(Box<String> prefs) {
    final raw = prefs.get(_prefKey);
    return ThemeMode.values
        .where((m) => m.name == raw)
        .cast<ThemeMode?>()
        .firstWhere((m) => m != null, orElse: () => ThemeMode.system)!;
  }
}

class AppTheme {
  static ThemeData light() => _base(brightness: Brightness.light);
  static ThemeData dark() => _base(brightness: Brightness.dark);

  static ThemeData _base({required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryGreen,
      brightness: brightness,
      primary: AppColors.primaryGreen,
      secondary: AppColors.skyBlue,
      tertiary: AppColors.gold,
      surface: isDark ? const Color(0xFF121916) : const Color(0xFFF6FBF7),
    );

    final textTheme = GoogleFonts.notoSansTamilTextTheme()
        .merge(GoogleFonts.notoSansTextTheme())
        .apply(
          bodyColor: isDark ? Colors.white : const Color(0xFF0C120E),
          displayColor: isDark ? Colors.white : const Color(0xFF0C120E),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF3FAF4),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF131B17) : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF131B17) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.06)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.06)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

