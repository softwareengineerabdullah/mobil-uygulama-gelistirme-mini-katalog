import 'package:flutter/material.dart';

/// Karanlık oda paleti: antrasit zemin, kâğıt beyazı yazı,
/// safelight kırmızısı yalnızca aktif durumlar ve rozetler için.
abstract final class GrenColors {
  static const ink = Color(0xFF121212); // zemin
  static const surface = Color(0xFF1C1C1C); // kart
  static const raised = Color(0xFF262626);
  static const line = Color(0xFF2E2E2E);
  static const paper = Color(0xFFF4F1EA); // ana metin
  static const mute = Color(0xFF9C988F);
  static const faint = Color(0xFF66635D);
  static const safelight = Color(0xFFE53935);
  static const filmBase = Color(0xFF0A0908); // negatif şerit
  static const edgePrint = Color(0xFFE2A54C); // film kenar yazısı (turuncu)
}

abstract final class GrenText {
  static const mono = 'PlexMono';

  static const TextStyle label = TextStyle(
    fontFamily: mono,
    fontSize: 11,
    letterSpacing: 1.4,
    fontWeight: FontWeight.w500,
    color: GrenColors.mute,
  );
}

ThemeData buildGrenTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.dark);
  final scheme = const ColorScheme.dark(
    surface: GrenColors.ink,
    onSurface: GrenColors.paper,
    primary: GrenColors.paper,
    onPrimary: GrenColors.ink,
    secondary: GrenColors.safelight,
    onSecondary: Colors.white,
    error: GrenColors.safelight,
    outline: GrenColors.line,
    surfaceContainerHighest: GrenColors.raised,
  );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: GrenColors.ink,
    splashFactory: InkSparkle.splashFactory,
    textTheme: base.textTheme.apply(bodyColor: GrenColors.paper, displayColor: GrenColors.paper).copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: GrenColors.paper,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.3, color: GrenColors.paper),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: GrenColors.ink,
      surfaceTintColor: Colors.transparent,
      foregroundColor: GrenColors.paper,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: GrenColors.surface,
      hintStyle: const TextStyle(color: GrenColors.faint),
      prefixIconColor: GrenColors.mute,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: GrenColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: GrenColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: GrenColors.mute)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GrenColors.paper,
        foregroundColor: GrenColors.ink,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: GrenColors.raised,
      contentTextStyle: const TextStyle(color: GrenColors.paper),
      actionTextColor: GrenColors.safelight,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(color: GrenColors.line, thickness: 1, space: 1),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}
