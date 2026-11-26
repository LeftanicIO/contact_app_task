import 'package:flutter/material.dart';

/// Design tokens extracted from the Figma file
/// "Contact App (Copy)" — Route Mobile Diploma.
///
/// Figma: https://www.figma.com/design/AJKUAZ1gmwTWd72MHI7L9y
/// Page "Documentation" contains the spec board, page "UI" the screens.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------
  // Brand palette (documented in the Figma "Colors" section)
  // ---------------------------------------------------------------------

  /// Main app background, surfaces and text fields.
  static const Color darkBlue = Color(0xFF29384D);

  /// Card / button text, icons on gold and pure white highlights.
  static const Color white = Color(0xFFFFFFFF);

  /// Hints, secondary labels and body copy on dark blue.
  static const Color lightBlue = Color(0xFFE2F4F6);

  /// Primary accent: buttons, titles, borders, logo.
  static const Color gold = Color(0xFFFFF1D4);

  /// Destructive actions (delete button, form error border).
  static const Color red = Color(0xFFEE403D);

  // ---------------------------------------------------------------------
  // Semantic aliases used by the UI layer
  // ---------------------------------------------------------------------

  static const Color scaffoldBackground = darkBlue;
  static const Color surface = darkBlue;
  static const Color card = gold;
  static const Color primary = gold;
  static const Color onPrimary = darkBlue;
  static const Color title = gold;
  static const Color body = lightBlue;
  static const Color hint = lightBlue;
  static const Color border = gold;
  static const Color cursor = gold;
  static const Color danger = red;

  /// Slightly darker gold used for the pressed/overlay state of buttons.
  static const Color goldPressed = Color(0xFFE9D9B8);

  /// Border color of the input fields when focused.
  static const Color borderFocused = gold;

  /// Transparent overlay (Figma "Overlay Color: Transparent").
  static const Color overlay = Color(0x00000000);
}
