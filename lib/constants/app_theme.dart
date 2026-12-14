import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        error: AppColors.danger,
      ),
      scaffoldBackgroundColor: AppColors.background,
      useMaterial3: true,
      // Hilangkan efek ripple berlebihan
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
    return base.copyWith(textTheme: _jakarta(base.textTheme));
  }

  /// `GoogleFonts.plusJakartaSansTextTheme` memakai TextTheme dari
  /// `flutter/material.dart`, yang tipenya berbeda dari `material_ui`.
  static TextTheme _jakarta(TextTheme t) {
    TextStyle font(TextStyle? style) =>
        GoogleFonts.plusJakartaSans(textStyle: style);
    return TextTheme(
      displayLarge: font(t.displayLarge),
      displayMedium: font(t.displayMedium),
      displaySmall: font(t.displaySmall),
      headlineLarge: font(t.headlineLarge),
      headlineMedium: font(t.headlineMedium),
      headlineSmall: font(t.headlineSmall),
      titleLarge: font(t.titleLarge),
      titleMedium: font(t.titleMedium),
      titleSmall: font(t.titleSmall),
      bodyLarge: font(t.bodyLarge),
      bodyMedium: font(t.bodyMedium),
      bodySmall: font(t.bodySmall),
      labelLarge: font(t.labelLarge),
      labelMedium: font(t.labelMedium),
      labelSmall: font(t.labelSmall),
    );
  }
}
