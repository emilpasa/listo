import 'package:flutter/material.dart';

const navy = Color(0xFF0B1633);
const neonBlue = Color(0xFF2F7BFF);
const green = Color(0xFF1FBF75);
const lightGrey = Color(0xFFF2F4F8);

ThemeData listoTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: neonBlue,
    brightness: brightness,
  ).copyWith(
    primary: dark ? const Color(0xFF6EA2FF) : const Color(0xFF1F63E0),
    onPrimary: dark ? navy : Colors.white,
    secondary: green,
    surface: dark ? navy : lightGrey,
    onSurface: dark ? Colors.white : navy,
  );
  final radius = BorderRadius.circular(20);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? const Color(0xFF16234A) : Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
