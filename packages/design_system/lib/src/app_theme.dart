import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const navy = Color(0xFF0A1128);
  static const navySurface = Color(0xFF141D3B);
  static const navyRaised = Color(0xFF1B2650);
  static const lime = Color(0xFFC6F432);
  static const limeDeep = Color(0xFF3F5B00);
  static const paper = Color(0xFFF6F7FB);

  // Status colours come in a bright version for dark surfaces and a deep one
  // for light surfaces, so the text keeps its contrast in both themes.
  static Color open(Brightness b) =>
      b == Brightness.dark ? const Color(0xFF4ADE80) : const Color(0xFF166534);
  static Color closed(Brightness b) =>
      b == Brightness.dark ? const Color(0xFFFF9B9B) : const Color(0xFF9B1C1C);
  static Color gold(Brightness b) =>
      b == Brightness.dark ? const Color(0xFFFFD166) : const Color(0xFF7A5200);
}

/// Spacing steps used across the app.
abstract final class Gap {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

/// Corner radii: small controls, cards, large sheets.
abstract final class Radii {
  static const sm = 12.0;
  static const md = 18.0;
  static const lg = 24.0;
  static const pill = 999.0;
}

abstract final class AppTheme {
  static const minTarget = 48.0;

  /// Fonts come from Google Fonts on first use. Tests switch this off so they
  /// do not reach for the network.
  static bool webFonts = true;

  /// Shimmer on loading placeholders. Tests switch this off so a screen can settle.
  static bool liveEffects = true;

  static ThemeData dark({String language = 'en'}) => _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.lime,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.lime,
      onPrimary: AppColors.navy,
      surface: AppColors.navy,
      onSurface: Colors.white,
      surfaceContainer: AppColors.navySurface,
      surfaceContainerHigh: AppColors.navyRaised,
      outlineVariant: const Color(0xFF2C3868),
    ),
    language,
  );

  static ThemeData light({String language = 'en'}) => _build(
    ColorScheme.fromSeed(seedColor: AppColors.limeDeep).copyWith(
      primary: AppColors.limeDeep,
      onPrimary: Colors.white,
      surface: AppColors.paper,
      onSurface: AppColors.navy,
      surfaceContainer: Colors.white,
      surfaceContainerHigh: const Color(0xFFEDEFF7),
      outlineVariant: const Color(0xFFDADFEE),
    ),
    language,
  );

  static TextTheme _text(Brightness brightness, String language) {
    final base = ThemeData(brightness: brightness).textTheme;
    final sized = base.copyWith(
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 18),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 16),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
    if (!webFonts) return sized;
    if (language == 'ar') return GoogleFonts.cairoTextTheme(sized);
    // Inter reads cleanly at small sizes; Sora gives the headings some character.
    final body = GoogleFonts.interTextTheme(sized);
    TextStyle? heading(TextStyle? style) =>
        GoogleFonts.sora(textStyle: style, letterSpacing: -0.3);
    return body.copyWith(
      headlineLarge: heading(sized.headlineLarge),
      headlineMedium: heading(sized.headlineMedium),
      headlineSmall: heading(sized.headlineSmall),
      titleLarge: heading(sized.titleLarge),
    );
  }

  static ThemeData _build(ColorScheme scheme, String language) {
    const size = Size(minTarget, 54);
    final text = _text(scheme.brightness, language);
    final label = text.labelLarge?.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w700,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.sm + 2),
    );
    OutlineInputBorder field([Color? colour, double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.sm + 2),
          borderSide: colour == null
              ? BorderSide.none
              : BorderSide(color: colour, width: width),
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(vertical: 6),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: size,
          textStyle: label,
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          textStyle: label,
          shape: shape,
          side: BorderSide(color: scheme.outlineVariant, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTarget, minTarget),
          textStyle: label,
          shape: shape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: field(),
        enabledBorder: field(scheme.outlineVariant),
        focusedBorder: field(scheme.primary, 2),
        errorBorder: field(scheme.error),
        focusedErrorBorder: field(scheme.error, 2),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary.withValues(alpha: 0.2),
        showCheckmark: false,
        labelStyle: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.2),
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primary.withValues(alpha: 0.2),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
