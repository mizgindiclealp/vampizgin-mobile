import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Uygulama temaları – docs/05-ui-ux-guidelines.md §1
/// Başlıklar: Cinzel (gotik serif) · Gövde: Inter
abstract final class AppTheme {
  static const double radiusCard = 16;
  static const double radiusButton = 12;

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        scheme: const ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: AppColors.onBackground,
          secondary: AppColors.secondary,
          onSecondary: AppColors.background,
          surface: AppColors.surface,
          onSurface: AppColors.onBackground,
          surfaceContainerHighest: AppColors.surfaceHigh,
          onSurfaceVariant: AppColors.moon,
          error: AppColors.error,
          onError: AppColors.onBackground,
        ),
        background: AppColors.background,
      );

  static ThemeData get light => _build(
        brightness: Brightness.light,
        scheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: Color(0xFFB7801F),
          onSecondary: Colors.white,
          surface: AppColors.lightSurface,
          onSurface: AppColors.lightOnBackground,
          error: AppColors.error,
          onError: Colors.white,
        ),
        background: AppColors.lightBackground,
      );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color background,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
    );

    // Gövde Inter, başlıklar Cinzel
    final body = GoogleFonts.interTextTheme(base.textTheme);
    TextStyle? cinzel(TextStyle? s) => s == null ? null : GoogleFonts.cinzel(textStyle: s);
    final textTheme = body.copyWith(
      displayLarge: cinzel(body.displayLarge),
      displayMedium: cinzel(body.displayMedium),
      displaySmall: cinzel(body.displaySmall),
      headlineLarge: cinzel(body.headlineLarge),
      headlineMedium: cinzel(body.headlineMedium),
      headlineSmall: cinzel(body.headlineSmall),
      titleLarge: cinzel(body.titleLarge)?.copyWith(fontWeight: FontWeight.w700),
    ).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusButton),
    );
    const buttonSize = Size(48, 48); // min. dokunma alanı 48×48

    return base.copyWith(
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          foregroundColor: scheme.secondary,
          side: BorderSide(color: scheme.secondary),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.35),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.surfaceContainerHighest,
        contentTextStyle: TextStyle(color: scheme.onSurface),
      ),
    );
  }
}
