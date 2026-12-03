import 'package:flutter/material.dart';

// Charte : voir docs/identite-visuelle.md
const blueSignal = Color(0xFF0F5FD0);
const ink = Color(0xFF0E2A47);

/// Couleurs de sens (réussite, attention, information) qui complètent le schéma
/// Material. Elles servent à signaler un état ; le sens ne doit jamais reposer
/// sur la couleur seule : on y associe toujours une icône et un texte.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color infoContainer;
  final Color onInfoContainer;

  static const light = AppColors(
    success: Color(0xFF17784E),
    successContainer: Color(0xFFDDF3E8),
    onSuccessContainer: Color(0xFF0B3D27),
    warning: Color(0xFF8A5A00),
    warningContainer: Color(0xFFFFF4D1),
    onWarningContainer: Color(0xFF4D3300),
    info: Color(0xFF0F5FD0),
    infoContainer: Color(0xFFE3EEFC),
    onInfoContainer: Color(0xFF0A3A80),
  );

  static const dark = AppColors(
    success: Color(0xFF6FD0A0),
    successContainer: Color(0xFF0F3D2A),
    onSuccessContainer: Color(0xFFBFEBD3),
    warning: Color(0xFFFFC857),
    warningContainer: Color(0xFF3F2C00),
    onWarningContainer: Color(0xFFFFE3A3),
    info: Color(0xFF9CC3F5),
    infoContainer: Color(0xFF12335C),
    onInfoContainer: Color(0xFFD3E4FB),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
  }) =>
      AppColors(
        success: success ?? this.success,
        successContainer: successContainer ?? this.successContainer,
        onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
        warning: warning ?? this.warning,
        warningContainer: warningContainer ?? this.warningContainer,
        onWarningContainer: onWarningContainer ?? this.onWarningContainer,
        info: info ?? this.info,
        infoContainer: infoContainer ?? this.infoContainer,
        onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  /// Couleurs de sens du thème courant.
  AppColors get appColors => Theme.of(this).extension<AppColors>() ?? AppColors.light;
}

/// Espacements (multiples de 4) : à utiliser plutôt que des valeurs en dur.
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

ColorScheme _scheme(Brightness brightness) {
  final seeded = ColorScheme.fromSeed(seedColor: blueSignal, brightness: brightness);
  if (brightness == Brightness.light) {
    return seeded.copyWith(
      primary: blueSignal,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD9E6FA),
      onPrimaryContainer: ink,
      secondary: ink,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFE3EAF3),
      onSecondaryContainer: ink,
      tertiary: const Color(0xFF17784E),
      onTertiary: Colors.white,
      error: const Color(0xFFC63D2F),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: ink,
      onSurfaceVariant: const Color(0xFF47596E),
      outline: const Color(0xFF6F8299),
      outlineVariant: const Color(0xFFDCE4EE),
    );
  }
  return seeded.copyWith(
    primary: const Color(0xFF9CC3F5),
    onPrimary: ink,
    surface: const Color(0xFF0F2237),
    onSurface: const Color(0xFFE6EDF5),
    onSurfaceVariant: const Color(0xFFB4C2D3),
    outline: const Color(0xFF7F93AA),
    outlineVariant: const Color(0xFF2A3F57),
    error: const Color(0xFFFF8A7D),
    onError: const Color(0xFF3B0A05),
  );
}

ThemeData buildTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final scheme = _scheme(brightness);
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Inter',
    // Zones tactiles d'au moins 48 px, y compris sur ordinateur.
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
  TextStyle? sora(TextStyle? s, FontWeight w) => s?.copyWith(fontFamily: 'Sora', fontWeight: w);
  final t = base.textTheme;
  final shape12 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );

  return base.copyWith(
    scaffoldBackgroundColor: light ? const Color(0xFFF4F7FB) : const Color(0xFF0A1828),
    extensions: [light ? AppColors.light : AppColors.dark],
    textTheme: t.copyWith(
      headlineSmall: sora(t.headlineSmall, FontWeight.w800),
      titleLarge: sora(t.titleLarge, FontWeight.w800),
      titleMedium: sora(t.titleMedium, FontWeight.w600),
      titleSmall: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: t.bodyLarge?.copyWith(height: 1.45),
      bodyMedium: t.bodyMedium?.copyWith(height: 1.45),
      bodySmall: t.bodySmall?.copyWith(height: 1.4),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: light ? ink : const Color(0xFF0F2237),
      foregroundColor: light ? Colors.white : const Color(0xFFE6EDF5),
      scrolledUnderElevation: 0,
      titleTextStyle: sora(t.titleLarge, FontWeight.w800)?.copyWith(
        color: light ? Colors.white : const Color(0xFFE6EDF5),
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surface,
      border: border(scheme.outline),
      enabledBorder: border(scheme.outline),
      focusedBorder: border(scheme.primary, 2),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 2),
      disabledBorder: border(scheme.outlineVariant),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 48), shape: shape12),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: shape12,
        side: BorderSide(color: scheme.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), shape: shape12),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: 8,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      iconColor: scheme.onSurfaceVariant,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: shape12,
      backgroundColor: light ? ink : const Color(0xFFE6EDF5),
      contentTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        height: 1.4,
        color: light ? Colors.white : ink,
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: scheme.primaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
  );
}
