import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ═══════════════════════════════════════════════════════
//  EARNPAL DESIGN SYSTEM v3.0
//  Dark EdTech — Duolingo energy × Notion clarity × Linear polish
//  Background: Near-black #0D0D1A  
//  Brand: Deep purple → violet → lavender
//  Accent: Streak orange · XP gold · Success green
// ═══════════════════════════════════════════════════════

class AppColors {
  // ── Background layers (dark theme) ──
  static const Color bg         = Color(0xFF0D0D1A); // canvas
  static const Color bgCard     = Color(0xFF1A1A2E); // card surface
  static const Color bgCardAlt  = Color(0xFF16213E); // secondary card
  static const Color bgElevated = Color(0xFF1E1E35); // elevated surface
  static const Color bgInput    = Color(0xFF12122A); // input fields

  // ── Purple brand ──
  static const Color purple900  = Color(0xFF3B0764);
  static const Color purple800  = Color(0xFF581C87);
  static const Color purple700  = Color(0xFF6D28D9);
  static const Color purple600  = Color(0xFF7C3AED);
  static const Color purple500  = Color(0xFF8B5CF6);
  static const Color purple400  = Color(0xFFA78BFA);
  static const Color purple300  = Color(0xFFC4B5FD);
  static const Color purple200  = Color(0xFFDDD6FE);
  static const Color purpleGlow = Color(0x337C3AED); // 20% for glow

  // ── Semantic colors ──
  static const Color streakOrange = Color(0xFFFF6B35);
  static const Color streakAmber  = Color(0xFFFFB800);
  static const Color xpGold       = Color(0xFFFFD700);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color errorRed     = Color(0xFFEF4444);
  static const Color infoBlue     = Color(0xFF3B82F6);
  static const Color telegramBlue = Color(0xFF2AABEE);

  // ── Text ──
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0A0B8);
  static const Color textMuted     = Color(0xFF6B6B8A);
  static const Color textDisabled  = Color(0xFF3D3D5C);

  // ── Borders ──
  static const Color border      = Color(0xFF2A2A45);
  static const Color borderLight = Color(0xFF1E1E38);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [purple700, purple600],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF1A0533), Color(0xFF0D0D1A)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF1E1035), bgCard],
  );

  static const LinearGradient streakGradient = LinearGradient(
    colors: [streakOrange, Color(0xFFFF9500)],
  );

  static const LinearGradient xpGradient = LinearGradient(
    colors: [xpGold, streakAmber],
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [successGreen, Color(0xFF22C55E)],
  );

  // ── Course accent colors ──
  static const Color courseViolet  = Color(0xFF7C3AED);
  static const Color courseTeal    = Color(0xFF0891B2);
  static const Color courseOrange  = Color(0xFFEA580C);
  static const Color courseGreen   = Color(0xFF059669);
  static const Color courseRose    = Color(0xFFE11D48);
  static const Color courseIndigo  = Color(0xFF4338CA);
  static const Color coursePink    = Color(0xFFDB2777);
  static const Color courseCyan    = Color(0xFF0E7490);
}

class AppSpacing {
  static const double xs   = 4.0;
  static const double sm   = 8.0;
  static const double md   = 16.0;
  static const double lg   = 24.0;
  static const double xl   = 32.0;
  static const double xxl  = 48.0;
  static const double xxxl = 64.0;

  // Consistent card padding
  static const EdgeInsets cardPadding = EdgeInsets.all(16);
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: 20);

  // Touch targets (min 48dp per accessibility)
  static const double touchMin = 48.0;

  // Radius system
  static const double radiusXs   = 8.0;
  static const double radiusSm   = 12.0;
  static const double radiusMd   = 16.0;
  static const double radiusLg   = 20.0;
  static const double radiusXl   = 24.0;
  static const double radiusXxl  = 32.0;
  static const double radiusFull = 100.0;
}

class AppMotion {
  // Durations (150–300ms per UX guidelines)
  static const Duration micro  = Duration(milliseconds: 120);
  static const Duration fast   = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow   = Duration(milliseconds: 480);
  static const Duration page   = Duration(milliseconds: 360);

  // Curves
  static const Curve easeOut   = Curves.easeOutCubic;
  static const Curve easeIn    = Curves.easeInCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;
  static const Curve spring    = Curves.elasticOut;
  static const Curve decelerate = Curves.decelerate;
}

class AppTypography {
  // DM Sans — clean, Apple-like, premium
  static TextStyle display({Color color = AppColors.textPrimary}) =>
      GoogleFonts.dmSans(
        fontSize: 32, fontWeight: FontWeight.w800,
        color: color, height: 1.15, letterSpacing: -1.0,
      );

  static TextStyle h1({Color color = AppColors.textPrimary}) =>
      GoogleFonts.dmSans(
        fontSize: 26, fontWeight: FontWeight.w700,
        color: color, height: 1.2, letterSpacing: -0.5,
      );

  static TextStyle h2({Color color = AppColors.textPrimary}) =>
      GoogleFonts.dmSans(
        fontSize: 20, fontWeight: FontWeight.w700,
        color: color, height: 1.25, letterSpacing: -0.3,
      );

  static TextStyle h3({Color color = AppColors.textPrimary}) =>
      GoogleFonts.dmSans(
        fontSize: 17, fontWeight: FontWeight.w600,
        color: color, height: 1.35,
      );

  static TextStyle h4({Color color = AppColors.textPrimary}) =>
      GoogleFonts.dmSans(
        fontSize: 15, fontWeight: FontWeight.w600,
        color: color, height: 1.4,
      );

  static TextStyle body({Color color = AppColors.textSecondary}) =>
      GoogleFonts.dmSans(
        fontSize: 15, fontWeight: FontWeight.w400,
        color: color, height: 1.6,
      );

  static TextStyle bodyMd({Color color = AppColors.textSecondary}) =>
      GoogleFonts.dmSans(
        fontSize: 14, fontWeight: FontWeight.w400,
        color: color, height: 1.55,
      );

  static TextStyle label({Color color = AppColors.textPrimary}) =>
      GoogleFonts.dmSans(
        fontSize: 14, fontWeight: FontWeight.w600,
        color: color, height: 1.4,
      );

  static TextStyle caption({Color color = AppColors.textMuted}) =>
      GoogleFonts.dmSans(
        fontSize: 12, fontWeight: FontWeight.w500,
        color: color, height: 1.4, letterSpacing: 0.1,
      );

  static TextStyle overline({Color color = AppColors.purple400}) =>
      GoogleFonts.dmSans(
        fontSize: 11, fontWeight: FontWeight.w700,
        color: color, letterSpacing: 1.2, height: 1.2,
      );

  static TextStyle button({Color color = AppColors.textPrimary}) =>
      GoogleFonts.dmSans(
        fontSize: 15, fontWeight: FontWeight.w700,
        color: color, letterSpacing: 0.1,
      );

  static TextStyle micro({Color color = AppColors.textMuted}) =>
      GoogleFonts.dmSans(
        fontSize: 11, fontWeight: FontWeight.w500,
        color: color, height: 1.3,
      );
}

class AppShadows {
  static List<BoxShadow> card = [
    BoxShadow(
      color: Colors.black.withOpacity(0.3),
      blurRadius: 16, offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> button = [
    BoxShadow(
      color: AppColors.purple600.withOpacity(0.4),
      blurRadius: 20, offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> glow(Color color, {double opacity = 0.3}) => [
    BoxShadow(
      color: color.withOpacity(opacity),
      blurRadius: 24, spreadRadius: 2,
    ),
  ];
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.purple600,
      secondary: AppColors.purple400,
      surface: AppColors.bgCard,
      background: AppColors.bg,
      error: AppColors.errorRed,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.textPrimary,
      onBackground: AppColors.textPrimary,
    ),
    textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: AppColors.textPrimary, size: 22),
    ),
    cardTheme: CardThemeData(
      color: AppColors.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.purple600,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        textStyle: AppTypography.button(color: Colors.white),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.bgInput,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.purple500, width: 2),
      ),
      hintStyle: AppTypography.body(color: AppColors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border, thickness: 1, space: 0,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
      },
    ),
  );
}
