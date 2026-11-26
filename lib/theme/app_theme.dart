import 'package:flutter/material.dart';

/// Tema monocromático: blancos, negros y grises (claro y oscuro segun el sistema).
class AppTheme {
  static ThemeData get light => _build(
    const ColorScheme.light(
      primary: Color(0xFF111111),
      onPrimary: Colors.white,
      secondary: Color(0xFF616161),
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF111111),
      error: Color(0xFF424242),
      onError: Colors.white,
      outline: Color(0xFF9E9E9E),
    ),
    Colors.white,
    const Color(0xFFD6D6D6),
  );

  static ThemeData get dark => _build(
    const ColorScheme.dark(
      primary: Colors.white,
      onPrimary: Colors.black,
      secondary: Color(0xFFBDBDBD),
      onSecondary: Colors.black,
      surface: Color(0xFF0D0D0D),
      onSurface: Color(0xFFEDEDED),
      error: Color(0xFFBDBDBD),
      onError: Colors.black,
      outline: Color(0xFF757575),
    ),
    Colors.black,
    const Color(0xFF3A3A3A),
  );

  static ThemeData _build(ColorScheme s, Color bg, Color indicator) => ThemeData(
    useMaterial3: true,
    colorScheme: s,
    scaffoldBackgroundColor: bg,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: bg,
      indicatorColor: indicator,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    ),
  );
}

/// Gris de fondo para tarjetas.
Color cardColorOf(BuildContext c) => Theme.of(c).brightness == Brightness.dark
    ? const Color(0xFF222222)
    : const Color(0xFFF0F0F0);
