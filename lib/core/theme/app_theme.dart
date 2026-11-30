import 'package:flutter/material.dart';

/// Warm, playful photobooth palette inspired by Indonesian studio strips:
/// coral, marigold, jade and batik brown on a cream canvas.
abstract final class JepretYukColors {
  static const canvas = Color(0xFFFFF7EF);
  static const canvasDeep = Color(0xFFFDEBDA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceTint = Color(0xFFFFF3E8);
  static const ink = Color(0xFF241F1C);
  static const inkSoft = Color(0xFF4A403A);
  static const muted = Color(0xFF8A7C72);
  static const primary = Color(0xFFFF6B4A);
  static const primaryPressed = Color(0xFFE95839);
  static const primarySoft = Color(0xFFFFE1D6);
  static const marigold = Color(0xFFF5A524);
  static const jade = Color(0xFF1F8A70);
  static const lavender = Color(0xFF9A70E8);
  static const peach = Color(0xFFFFD6B0);
  static const batik = Color(0xFF7B4A22);
  static const border = Color(0xFFF0E2D6);
  static const borderStrong = Color(0xFFE3D0C0);
  static const success = Color(0xFF27845A);
  static const error = Color(0xFFBE3F3F);
  static const cameraBackground = Color(0xFF17130F);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE3CE), Color(0xFFFFC9A8), Color(0xFFFFB4A0)],
  );

  static const sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B4A), Color(0xFFF5A524)],
  );

  static const batikGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7B4A22), Color(0xFFB98A54)],
  );
}

abstract final class JepretYukSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
}

abstract final class JepretYukRadii {
  static const double control = 14;
  static const double card = 20;
  static const double panel = 28;
  static const double pill = 999;
}

abstract final class JepretYukShadows {
  static const soft = [
    BoxShadow(
      color: Color(0x14241F1C),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];

  static const lifted = [
    BoxShadow(
      color: Color(0x1F241F1C),
      blurRadius: 26,
      offset: Offset(0, 12),
    ),
  ];
}

abstract final class JepretYukTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: JepretYukColors.primary,
      primary: JepretYukColors.primary,
      secondary: JepretYukColors.marigold,
      tertiary: JepretYukColors.jade,
      surface: JepretYukColors.surface,
      error: JepretYukColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: JepretYukColors.canvas,
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: JepretYukColors.ink,
          fontSize: 34,
          height: 1.08,
          letterSpacing: -0.6,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: TextStyle(
          color: JepretYukColors.ink,
          fontSize: 28,
          height: 1.12,
          letterSpacing: -0.4,
          fontWeight: FontWeight.w800,
        ),
        headlineSmall: TextStyle(
          color: JepretYukColors.ink,
          fontSize: 24,
          height: 1.16,
          letterSpacing: -0.3,
          fontWeight: FontWeight.w800,
        ),
        titleLarge: TextStyle(
          color: JepretYukColors.ink,
          fontSize: 20,
          height: 1.25,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: JepretYukColors.ink,
          fontSize: 16,
          height: 1.3,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: JepretYukColors.inkSoft,
          fontSize: 16,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          color: JepretYukColors.inkSoft,
          fontSize: 14,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          color: JepretYukColors.muted,
          fontSize: 12,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 15,
          height: 1.3,
          fontWeight: FontWeight.w700,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          height: 1.3,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: JepretYukColors.canvas,
        foregroundColor: JepretYukColors.ink,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: JepretYukColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: JepretYukColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: JepretYukColors.primarySoft,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected)
                ? JepretYukColors.primaryPressed
                : JepretYukColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? JepretYukColors.primaryPressed
                : JepretYukColors.muted,
            size: 24,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: JepretYukColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JepretYukRadii.card),
          side: const BorderSide(color: JepretYukColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: JepretYukColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: JepretYukColors.borderStrong,
          disabledForegroundColor: JepretYukColors.muted,
          minimumSize: const Size(0, 54),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: JepretYukColors.ink,
          backgroundColor: JepretYukColors.surface,
          minimumSize: const Size(0, 52),
          side: const BorderSide(color: JepretYukColors.borderStrong),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: JepretYukColors.primaryPressed,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: JepretYukColors.surface,
        selectedColor: JepretYukColors.primary,
        side: const BorderSide(color: JepretYukColors.border),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: JepretYukColors.inkSoft,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: JepretYukColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JepretYukRadii.control),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: JepretYukColors.border,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: JepretYukColors.primary,
      ),
    );
  }
}
