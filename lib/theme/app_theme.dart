// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // Light Editorial palette
  static const Color lightBackground = Color(0xFFFAF9F6);
  static const Color lightSurface = Color(0xFFF1EFEA);
  static const Color lightBorder = Color(0xFFE5E2DA);
  static const Color lightInk = Color(0xFF1A1B1E);
  static const Color lightMuted = Color(0xFF666972);

  // Midnight Focus palette
  static const Color darkBackground = Color(0xFF12141A);
  static const Color darkSurface = Color(0xFF1C2029);
  static const Color darkSurfaceElevated = Color(0xFF232834);
  static const Color darkBorder = Color(0xFF2B303E);
  static const Color darkInk = Color(0xFFF3F4F6);
  static const Color darkMuted = Color(0xFF9CA3AF);
  static const Color darkAccent = Color(0xFF5B5CE6);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: lightInk,
      brightness: Brightness.light,
      surface: lightBackground,
      primary: lightInk,
      onPrimary: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackground,
        foregroundColor: lightInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: lightInk,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: const Color(0xFFFBBF24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: lightBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: lightBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: darkAccent,
      brightness: Brightness.dark,
      surface: darkBackground,
      primary: darkAccent,
      onPrimary: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: darkInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: darkSurfaceElevated,
        contentTextStyle: const TextStyle(color: darkInk),
        actionTextColor: const Color(0xFF818CF8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
