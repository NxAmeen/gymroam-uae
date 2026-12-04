import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const navy = Color(0xFF0A1128);
  static const navySurface = Color(0xFF141D3B);
  static const lime = Color(0xFFC6F432);
  static const limeDeep = Color(0xFF3F5B00);
  static const paper = Color(0xFFF6F7FB);
}

abstract final class AppTheme {
  static const minTarget = 48.0;

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.lime,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.lime,
      onPrimary: AppColors.navy,
      surface: AppColors.navy,
      onSurface: Colors.white,
      surfaceContainer: AppColors.navySurface,
    ),
  );

  static ThemeData light() => _build(
    ColorScheme.fromSeed(seedColor: AppColors.limeDeep).copyWith(
      primary: AppColors.limeDeep,
      onPrimary: Colors.white,
      surface: AppColors.paper,
      onSurface: AppColors.navy,
      surfaceContainer: Colors.white,
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    const size = Size(minTarget, 52);
    const label = TextStyle(fontSize: 17, fontWeight: FontWeight.w600);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 18),
        bodyMedium: TextStyle(fontSize: 16),
        headlineSmall: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: size, textStyle: label),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: size, textStyle: label),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: size),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
