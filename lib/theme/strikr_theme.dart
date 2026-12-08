import 'package:material_ui/material_ui.dart';

abstract final class StrikrColors {
  static const background = Color(0xFF07110D);
  static const backgroundDeep = Color(0xFF050A08);
  static const surface = Color(0xFF111C16);
  static const surfaceRaised = Color(0xFF17251C);
  static const border = Color(0xFF27372C);
  static const accent = Color(0xFFB8F34A);
  static const accentSecondary = Color(0xFF51D486);
  static const textPrimary = Color(0xFFF4F7F2);
  static const textSecondary = Color(0xFFA0AEA4);
  static const danger = Color(0xFFFF6B6B);
}

ThemeData buildStrikrTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: StrikrColors.accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: StrikrColors.accent,
        onPrimary: StrikrColors.backgroundDeep,
        secondary: StrikrColors.accentSecondary,
        surface: StrikrColors.surface,
        onSurface: StrikrColors.textPrimary,
        error: StrikrColors.danger,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: StrikrColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: StrikrColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: StrikrColors.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: StrikrColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      margin: EdgeInsets.zero,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: StrikrColors.backgroundDeep,
      indicatorColor: StrikrColors.accent.withValues(alpha: 0.16),
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        return TextStyle(
          color: states.contains(WidgetState.selected)
              ? StrikrColors.accent
              : StrikrColors.textSecondary,
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        return IconThemeData(
          color: states.contains(WidgetState.selected)
              ? StrikrColors.accent
              : StrikrColors.textSecondary,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: StrikrColors.accent,
        foregroundColor: StrikrColors.backgroundDeep,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        minimumSize: const Size(0, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: StrikrColors.accent,
        foregroundColor: StrikrColors.backgroundDeep,
        elevation: 0,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: StrikrColors.surfaceRaised,
      labelStyle: const TextStyle(color: StrikrColors.textSecondary),
      hintStyle: const TextStyle(color: StrikrColors.textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: StrikrColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: StrikrColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: StrikrColors.accent, width: 1.5),
      ),
    ),
    dividerColor: StrikrColors.border,
  );
}
