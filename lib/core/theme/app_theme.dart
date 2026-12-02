import 'package:flutter/material.dart';

// Centraliza as cores: se mudar aqui, todas as telas acompanham.
abstract final class AppColors {
  static const Color background = Color(0xFF050505);
  static const Color card = Color(0xFF1D1D1D);
  static const Color red = Color(0xFFFF0909);
  static const Color white = Color(0xFFF8F8F8);
  static const Color muted = Color(0xFFAAAAAA);
  static const Color blueLink = Color(0xFF4978FF);
}

// Tema global do MaterialApp.
abstract final class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.red,
          surface: AppColors.card,
          onSurface: AppColors.white,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.red,
          selectionColor: Color(0x66FF0909),
          selectionHandleColor: AppColors.red,
        ),
      );
}
