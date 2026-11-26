import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Central place for all the design decisions from the Figma file.
///
/// Keeping the theme in one file means the screens only use simple widgets
/// and never hardcode colors or border radii.
class AppTheme {
  AppTheme._();

  /// The app is dark-blue with gold accents.
  static ThemeData get dark {
    final ThemeData base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBlue,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.gold,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.gold,
        onPrimary: AppColors.darkBlue,
        surface: AppColors.darkBlue,
        onSurface: AppColors.lightBlue,
        error: AppColors.red,
      ),
    );

    return base.copyWith(
      // -----------------------------------------------------------------
      // Text styles: Title Large 20 bold, Title Medium 16 bold, body small.
      // -----------------------------------------------------------------
      textTheme: base.textTheme.copyWith(
        titleLarge: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.gold,
        ),
        titleMedium: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.gold,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          color: AppColors.lightBlue,
        ),
        bodySmall: const TextStyle(
          fontSize: 12,
          color: AppColors.lightBlue,
        ),
      ),

      // -----------------------------------------------------------------
      // Text fields: dark blue fill, light blue hint, 2px gold border.
      // -----------------------------------------------------------------
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkBlue,
        hintStyle: const TextStyle(
          fontSize: 16,
          color: AppColors.lightBlue,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: _border(AppColors.gold),
        enabledBorder: _border(AppColors.gold),
        focusedBorder: _border(AppColors.gold),
        errorBorder: _border(AppColors.red),
        focusedErrorBorder: _border(AppColors.red),
        errorStyle: const TextStyle(
          fontSize: 12,
          color: AppColors.red,
        ),
      ),

      // -----------------------------------------------------------------
      // Buttons: gold background, dark blue text, rounded corners.
      // -----------------------------------------------------------------
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.darkBlue,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      // The round "+" button on the home screen.
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkBlue,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Gold cursor inside text fields.
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.gold,
        selectionColor: Color(0x55FFF1D4),
        selectionHandleColor: AppColors.gold,
      ),
    );
  }

  /// Small helper so every field has the same shape.
  static OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: 2),
    );
  }
}
