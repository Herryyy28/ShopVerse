import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/cupertino.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.accent,
        surface: AppColors.surfaceColor,
        error: AppColors.error,
        brightness: Brightness.light,
      ).copyWith(
        surfaceContainerHighest: AppColors.surface2,
      ),
      scaffoldBackgroundColor: AppColors.backgroundColor,
      textTheme: _buildTextTheme(base.textTheme, AppColors.textPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0, // iOS style: blur handled via slivers usually, or flat
        shadowColor: Colors.transparent,
        centerTitle: true, // iOS centers standard nav bar titles
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0x15000000), width: 0.5), // Subtle iOS border
        ),
        shadowColor: Colors.transparent,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x0C000000), // iOS subtle search/input grey
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), // iOS standard text field radius
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 17),
        prefixIconColor: AppColors.textMuted,
        suffixIconColor: AppColors.textMuted,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0, // No shadows
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // iOS prefers 12-14px radii
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 17, letterSpacing: -0.4),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0x0C000000),
        selectedColor: AppColors.primary,
        labelStyle: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        side: BorderSide.none,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)), // iOS Sheets are very rounded at top
        ),
        showDragHandle: true,
        dragHandleColor: Color(0xFFD1D1D6), // iOS standard grabber color
        dragHandleSize: Size(36, 5),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF323232), // iOS toast color
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        actionTextColor: AppColors.primaryLight,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFC6C6C8), thickness: 0.5, space: 0), // iOS standard separator
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) => Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? const Color(0xFF34C759) : const Color(0xFFE9E9EA)), // iOS green switch
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      cupertinoOverrideTheme: const CupertinoThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.backgroundColor,
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.accent,
        surface: AppColors.darkSurface,
        error: AppColors.error,
        brightness: Brightness.dark,
      ).copyWith(
        surfaceContainerHighest: AppColors.darkSurface2,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: _buildTextTheme(base.textTheme, Colors.white),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0x15FFFFFF), width: 0.5), // Subtle border
        ),
        shadowColor: Colors.transparent,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x1AFFFFFF), // Subtle input grey dark
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 17),
        prefixIconColor: Colors.white38,
        suffixIconColor: Colors.white38,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 17, letterSpacing: -0.4),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryLight,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0x1AFFFFFF),
        selectedColor: AppColors.primary,
        labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        side: BorderSide.none,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        showDragHandle: true,
        dragHandleColor: Color(0xFF5A5A5F),
        dragHandleSize: Size(36, 5),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1C1C1E),
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        actionTextColor: AppColors.primaryLight,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF38383A), thickness: 0.5, space: 0),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) => Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? const Color(0xFF32D74B) : const Color(0xFF39393D)), // iOS dark mode green
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      cupertinoOverrideTheme: const CupertinoThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.darkBackground,
        barBackgroundColor: AppColors.darkSurface,
        textTheme: CupertinoTextThemeData(
          primaryColor: Colors.white,
        ),
      ),
    );
  }

  // Mimic SF Pro / iOS Typography hierarchy using Inter
  static TextTheme _buildTextTheme(TextTheme base, Color primaryColor) {
    return GoogleFonts.interTextTheme(base).copyWith(
      displayLarge: GoogleFonts.inter(fontWeight: FontWeight.w700, color: primaryColor, fontSize: 40, letterSpacing: -0.5), // iOS Large Title max
      displayMedium: GoogleFonts.inter(fontWeight: FontWeight.w700, color: primaryColor, fontSize: 34, letterSpacing: -0.5), // iOS Large Title
      headlineLarge: GoogleFonts.inter(fontWeight: FontWeight.w600, color: primaryColor, fontSize: 28, letterSpacing: -0.4), // iOS Title 1
      headlineMedium: GoogleFonts.inter(fontWeight: FontWeight.w600, color: primaryColor, fontSize: 22, letterSpacing: -0.3), // iOS Title 2
      headlineSmall: GoogleFonts.inter(fontWeight: FontWeight.w600, color: primaryColor, fontSize: 20, letterSpacing: -0.2), // iOS Title 3
      titleLarge: GoogleFonts.inter(fontWeight: FontWeight.w600, color: primaryColor, fontSize: 17, letterSpacing: -0.4), // iOS Headline
      titleMedium: GoogleFonts.inter(fontWeight: FontWeight.w400, color: primaryColor, fontSize: 17, letterSpacing: -0.4), // iOS Body
      titleSmall: GoogleFonts.inter(fontWeight: FontWeight.w400, color: primaryColor, fontSize: 15, letterSpacing: -0.2), // iOS Callout
      bodyLarge: GoogleFonts.inter(fontWeight: FontWeight.w400, color: primaryColor, fontSize: 17, letterSpacing: -0.4), // iOS Body
      bodyMedium: GoogleFonts.inter(fontWeight: FontWeight.w400, color: primaryColor, fontSize: 15, letterSpacing: -0.2), // iOS Subheadline
      bodySmall: GoogleFonts.inter(fontWeight: FontWeight.w400, color: AppColors.textSecondary, fontSize: 13, letterSpacing: -0.1), // iOS Footnote
      labelLarge: GoogleFonts.inter(fontWeight: FontWeight.w600, color: primaryColor, fontSize: 15, letterSpacing: -0.2), // Button text
      labelMedium: GoogleFonts.inter(fontWeight: FontWeight.w400, color: AppColors.textSecondary, fontSize: 12, letterSpacing: 0), // iOS Caption 1
      labelSmall: GoogleFonts.inter(fontWeight: FontWeight.w400, color: AppColors.textMuted, fontSize: 11, letterSpacing: 0.1), // iOS Caption 2
    );
  }
}
