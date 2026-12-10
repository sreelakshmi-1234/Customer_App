import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFF3C3CCF);
  static const Color primaryDark = Color(0xFF2F32A8);
  static const Color accent = Color(0xFF5571F0);
  static const Color bottombarfocused = Color(0xFFFF4F00);
  static const Color bottombarunfocused = Color(0xFF4B5563);
  static const Color dashboardCard1 = Color(0xFFDBEAFE);
  static const Color dashboardCard2 = Color(0xFFFFEDD5);
  static const Color dashboardCard3 = Color(0xFFFEE2E2);
  static const Color textCard3 = Color(0xFFFF2700);
  static const Color day = Color(0xFFEA580C);
  static const Color completed = Color(0xFF227E00);
  static const Color medCount = Color(0xFFEA580C);
  static const Color profileselection = Color(0xFF4B5563);
  static const Color backgroundScreen = Color(0xFFF5F5F5);
  static const Color rating = Color(0xFFFBBC04);

  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Colors.white;

  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.black54;
  static const Color textTertiary = Color(0xFF4B5563);
  static const Color textQuaternary = Color(0xFF111827);

  static const Color success = Color(0xFF2EB872);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFE53935);

  static const Color border = Color(0xFFE0E0E0);
  static const Color cardLightBlue = Color(0xFFE9F0FF);
  static const Color cardLightYellow = Color(0xFFFFF1DA);
  static const Color cardLightRed = Color(0xFFFFE5E7);
}

class AppIcons {
  static const IconData home = Icons.home_rounded;
  static const IconData appointments = Icons.event_note_rounded;
  static const IconData hospitals = Icons.local_hospital_rounded;
  static const IconData reports = Icons.receipt_long_rounded;
  static const IconData bills = Icons.request_quote_rounded;

  static const IconData notification = Icons.notifications_none_rounded;
  static const IconData place = Icons.place_rounded;
  static const IconData hospital = Icons.local_hospital_rounded;
  static const IconData calendar = Icons.event_rounded;
  static const IconData visibility = Icons.visibility;
  static const IconData visibilityOff = Icons.visibility_off;
}

class AppTextStyles {
  static const double _defaultFontSize = 14.0;
  static const FontWeight _defaultWeight = FontWeight.normal;
  static const Color _defaultColor = Colors.black;

  static final TextStyle roboto = GoogleFonts.roboto(
    fontSize: _defaultFontSize,
    fontWeight: _defaultWeight,
    color: _defaultColor,
  );
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF4F4F6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}
