
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF183D32);
  static const Color cream = Color(0xFFF7F4EB);
  static const Color gold = Color(0xFFC9A66B);
  static const Color charcoal = Color(0xFF202824);

  static ThemeData lightTheme = buildTheme(Brightness.light);

  static ThemeData darkTheme = buildTheme(Brightness.dark);

  static ThemeData buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final colors = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: isDark ? gold : primary,
      secondary: gold,
      surface: isDark ? charcoal : cream,
    );

    final navigationBackground = isDark
        ? const Color(0xFF19221E)
        : Colors.white;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colors,

      scaffoldBackgroundColor: isDark ? charcoal : cream,

      fontFamily: GoogleFonts.poppins().fontFamily,

      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? charcoal : cream,
        foregroundColor: isDark ? gold : primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navigationBackground,
        indicatorColor: colors.primary.withValues(
          alpha: 0.15,
        ),
        elevation: 0,
        height: 72,
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: navigationBackground,
        elevation: 0,
        useIndicator: true,

        indicatorColor: colors.primary.withValues(
          alpha: 0.15,
        ),

        selectedIconTheme: IconThemeData(
          color: colors.primary,
          size: 25,
        ),

        unselectedIconTheme: IconThemeData(
          color: colors.onSurface.withValues(alpha: 0.65),
          size: 23,
        ),

        selectedLabelTextStyle: TextStyle(
          color: colors.primary,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),

        unselectedLabelTextStyle: TextStyle(
          color: colors.onSurface.withValues(alpha: 0.65),
          fontSize: 13,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? gold : primary,
          foregroundColor: isDark ? primary : Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? const Color(0xFF303A35)
            : Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colors.primary,
            width: 1.5,
          ),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: colors.onSurface.withValues(alpha: 0.10),
        thickness: 1,
      ),

      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6.0),
        radius: const Radius.circular(10),
        thumbColor: WidgetStatePropertyAll(
          colors.primary.withValues(alpha: 0.4),
        ),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? gold : primary,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: TextStyle(
          color: isDark ? primary : Colors.white,
          fontSize: 12,
        ),
      ),
    );
  }
}
