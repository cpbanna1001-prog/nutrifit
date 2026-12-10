import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get displayLarge => GoogleFonts.poppins(
      fontSize: 56, height: 1.15, fontWeight: FontWeight.w700, color: AppColors.textPrimary);

  static TextStyle get headlineLarge => GoogleFonts.poppins(
      fontSize: 36, height: 1.2, fontWeight: FontWeight.w700, color: AppColors.textPrimary);

  static TextStyle get headlineMedium => GoogleFonts.poppins(
      fontSize: 28, height: 1.25, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  static TextStyle get titleLarge => GoogleFonts.poppins(
      fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  static TextStyle get titleMedium => GoogleFonts.poppins(
      fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  static TextStyle get titleSmall => GoogleFonts.poppins(
      fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  static TextStyle get bodyLarge => GoogleFonts.poppins(
      fontSize: 16, height: 1.5, fontWeight: FontWeight.w400, color: AppColors.textPrimary);

  static TextStyle get bodyMedium => GoogleFonts.poppins(
      fontSize: 14, height: 1.5, fontWeight: FontWeight.w400, color: AppColors.textSecondary);

  static TextStyle get bodySmall => GoogleFonts.poppins(
      fontSize: 12, height: 1.4, fontWeight: FontWeight.w400, color: AppColors.textSecondary);

  static TextStyle get labelLarge => GoogleFonts.poppins(
      fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  static TextStyle get labelMedium => GoogleFonts.poppins(
      fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary);

  static TextStyle get labelSmall => GoogleFonts.poppins(
      fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: AppColors.textSecondary);
}
