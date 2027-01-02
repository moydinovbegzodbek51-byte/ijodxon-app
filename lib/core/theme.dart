import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Ilova va mutolaa rejimi mavzulari.
enum ReadingThemeMode {
  light('light', "Yorug'", Icons.light_mode_rounded),
  sepia('sepia', 'Sepia', Icons.auto_stories_rounded),
  dark('dark', 'Tungi', Icons.dark_mode_rounded);

  const ReadingThemeMode(this.storageKey, this.label, this.icon);

  final String storageKey;
  final String label;
  final IconData icon;

  static ReadingThemeMode fromKey(String? key) {
    return ReadingThemeMode.values.firstWhere(
      (mode) => mode.storageKey == key,
      orElse: () => ReadingThemeMode.light,
    );
  }
}

/// Ranglar palitrasi — issiq, adabiy, sokin Material 3 dizayn.
class AppTheme {
  AppTheme._();

  // Yorug' mavzu ranglari
  static const Color lightBg = Color(0xFFFAF7F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF1ECE2);
  static const Color lightPrimary = Color(0xFF1B5E4B);
  static const Color lightSecondary = Color(0xFFC89B3C);
  static const Color lightText = Color(0xFF1E2421);
  static const Color lightMuted = Color(0xFF646C67);

  // Sepia (iliq qog'oz) mavzusi ranglari
  static const Color sepiaBg = Color(0xFFF2E7D3);
  static const Color sepiaSurface = Color(0xFFFAF1E2);
  static const Color sepiaSurfaceAlt = Color(0xFFE7D6BC);
  static const Color sepiaPrimary = Color(0xFF7D4427);
  static const Color sepiaSecondary = Color(0xFFC89B3C);
  static const Color sepiaText = Color(0xFF35281E);
  static const Color sepiaMuted = Color(0xFF6D5846);

  // Tungi mavzu ranglari
  static const Color darkBg = Color(0xFF121614);
  static const Color darkSurface = Color(0xFF1A201D);
  static const Color darkSurfaceAlt = Color(0xFF232B27);
  static const Color darkPrimary = Color(0xFF62B89F);
  static const Color darkSecondary = Color(0xFFD9AE54);
  static const Color darkText = Color(0xFFEBE5DA);
  static const Color darkMuted = Color(0xFFA0ABA5);

  /// Kitob sarlavhalari va mutolaa matni uchun `Lora` serif shrifti.
  static TextStyle serifStyle({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.lora(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Interfeys uchun `Plus Jakarta Sans` shrifti.
  static TextStyle uiStyle({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData buildTheme(ReadingThemeMode mode) {
    switch (mode) {
      case ReadingThemeMode.light:
        return _createTheme(
          brightness: Brightness.light,
          primary: lightPrimary,
          secondary: lightSecondary,
          scaffoldBg: lightBg,
          surface: lightSurface,
          surfaceContainer: lightSurfaceAlt,
          onSurface: lightText,
          mutedText: lightMuted,
        );
      case ReadingThemeMode.sepia:
        return _createTheme(
          brightness: Brightness.light,
          primary: sepiaPrimary,
          secondary: sepiaSecondary,
          scaffoldBg: sepiaBg,
          surface: sepiaSurface,
          surfaceContainer: sepiaSurfaceAlt,
          onSurface: sepiaText,
          mutedText: sepiaMuted,
        );
      case ReadingThemeMode.dark:
        return _createTheme(
          brightness: Brightness.dark,
          primary: darkPrimary,
          secondary: darkSecondary,
          scaffoldBg: darkBg,
          surface: darkSurface,
          surfaceContainer: darkSurfaceAlt,
          onSurface: darkText,
          mutedText: darkMuted,
        );
    }
  }

  static ThemeData _createTheme({
    required Brightness brightness,
    required Color primary,
    required Color secondary,
    required Color scaffoldBg,
    required Color surface,
    required Color surfaceContainer,
    required Color onSurface,
    required Color mutedText,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: primary,
      secondary: secondary,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceContainer,
      onSurfaceVariant: mutedText,
      outlineVariant: onSurface.withValues(alpha: isDark ? 0.14 : 0.09),
    );

    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(
      bodyColor: onSurface,
      displayColor: onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: baseTextTheme.copyWith(
        headlineMedium: GoogleFonts.lora(
          color: onSurface,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          height: 1.48,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: mutedText,
          height: 1.42,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: onSurface,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: onSurface.withValues(alpha: isDark ? 0.09 : 0.06),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: isDark ? 0.24 : 0.13),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : mutedText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : mutedText,
            size: 24,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceContainer,
        selectedColor: primary,
        labelStyle: GoogleFonts.plusJakartaSans(
          color: onSurface,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(
          color: colorScheme.onPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: onSurface.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: onSurface.withValues(alpha: 0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        hintStyle: TextStyle(color: mutedText.withValues(alpha: 0.85)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 48),
          side: BorderSide(color: primary.withValues(alpha: 0.45)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: onSurface.withValues(alpha: isDark ? 0.10 : 0.08),
        thickness: 1,
      ),
    );
  }
}
