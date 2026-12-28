import 'package:material_ui/material_ui.dart';

/// Paleta tomada del diseño del login.
abstract final class AppColors {
  static const primary = Color(0xFF791D3D); // guinda: botones y acentos
  static const text = Color(0xFF282428); // títulos y etiquetas
  static const textMuted = Color(0xFF625A60); // texto secundario
  static const border = Color(0xFFC5BAC0); // bordes de campos
  static const divider = Color(0xFFE8E1E5);
  static const background = Color(0xFFFFFFFF);
  static const error = Color(0xFFB3261E); // propuesto: no está en el diseño
}

final _radius = BorderRadius.circular(8);

OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: _radius,
      borderSide: BorderSide(color: color, width: width),
    );

final appTheme = ThemeData(
  fontFamily: 'Inter',
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    surface: AppColors.background,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textMuted,
    outline: AppColors.border,
    outlineVariant: AppColors.divider,
    error: AppColors.error,
  ),
  inputDecorationTheme: InputDecorationTheme(
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
    enabledBorder: _border(AppColors.border),
    focusedBorder: _border(AppColors.primary, 2),
    errorBorder: _border(AppColors.error),
    focusedErrorBorder: _border(AppColors.error, 2),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: _radius),
      textStyle: const TextStyle(
          fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600),
    ),
  ),
);
