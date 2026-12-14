import 'package:flutter/material.dart';

class AppTheme {
  static const Color coralWarm = Color(0xFFE88673);
  static const Color peachSoft = Color(0xFFCB7777);
  static const Color slateMid = Color(0xFF284255);
  static const Color deepTeal = Color(0xFF15293A);
  static const Color bottomCoralGlow = Color(0xFFBD6E69);

  static const Color accentMint = Color(0xFF5CE1CA);
  static const Color accentCoral = Color(0xFFFF8F7A);
  static const Color textPrimary = Color(0xFFF6F9FC);
  static const Color textSecondary = Color(0xFFBBD0DE);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      coralWarm,
      Color(0xFF7B5763),
      slateMid,
      deepTeal,
      Color(0xFF3E4554),
    ],
    stops: [0.0, 0.24, 0.55, 0.82, 1.0],
  );

  static ThemeData get themeData => ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        fontFamily: 'Segoe UI',
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: const ColorScheme.dark(
          primary: accentMint,
          secondary: accentCoral,
          surface: deepTeal,
        ),
      );
}
