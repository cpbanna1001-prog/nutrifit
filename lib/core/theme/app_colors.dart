import 'package:flutter/material.dart';

/// Centralized design tokens for NutriFit's premium wellness aesthetic.
class AppColors {
  AppColors._();

  // Primary brand palette
  static const Color primary = Color(0xFF245C43); // Primary forest green
  static const Color deepForest = Color(0xFF173D2D); // Deep forest green
  static const Color secondary = Color(0xFF5F9276); // Secondary green
  static const Color softSage = Color(0xFFE4EEE5); // Soft sage
  static const Color paleSage = Color(0xFFF1F5EF); // Pale sage
  static const Color warmCream = Color(0xFFFAF8F2); // Warm cream

  // Neutrals
  static const Color white = Color(0xFFFFFFFF); // Pure white
  static const Color textPrimary = Color(0xFF202820); // Main text
  static const Color textSecondary = Color(0xFF727970); // Secondary text
  static const Color border = Color(0xFFE5E9E2); // Subtle border
  static const Color borderLight = Color(0xFFF0F3ED); // Very subtle border

  // Accent & Functional colors
  static const Color accent = Color(0xFFE99A52); // Warm orange accent
  static const Color success = Color(0xFF31835A); // Success green
  static const Color warning = Color(0xFFD99A35); // Warning amber
  static const Color error = Color(0xFFC6534B); // Soft error red

  // Semantic surfaces & aliases
  static const Color background = warmCream;
  static const Color surface = white;
  static const Color surfaceMuted = paleSage;
  static const Color lightGreen = softSage; // backwards-compatible alias
}
