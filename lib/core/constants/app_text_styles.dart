import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle _p(double size, FontWeight weight, [Color? color]) => TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color ?? AppColors.textPrimary,
        height: 1.4,
      );

  // Display
  static TextStyle get displayLarge => _p(32, FontWeight.w700);
  static TextStyle get displayMedium => _p(28, FontWeight.w700);

  // Headings
  static TextStyle get headingXL => _p(24, FontWeight.w700);
  static TextStyle get headingLarge => _p(20, FontWeight.w700);
  static TextStyle get headingMedium => _p(18, FontWeight.w600);
  static TextStyle get headingSmall => _p(16, FontWeight.w600);

  // Body
  static TextStyle get bodyLarge => _p(15, FontWeight.w500);
  static TextStyle get bodyMedium => _p(14, FontWeight.w400);
  static TextStyle get bodySmall => _p(13, FontWeight.w400, AppColors.textSecondary);

  // Caption
  static TextStyle get captionLarge => _p(12, FontWeight.w300, AppColors.textSecondary);
  static TextStyle get captionSmall => _p(11, FontWeight.w300, AppColors.textHint);

  // Label
  static TextStyle get labelLarge => _p(14, FontWeight.w600);
  static TextStyle get labelMedium => _p(12, FontWeight.w600, AppColors.textSecondary);
  static TextStyle get labelSmall => _p(10, FontWeight.w600);

  // Button
  static TextStyle get buttonLarge => _p(16, FontWeight.w700).copyWith(letterSpacing: 0.5);
  static TextStyle get buttonMedium => _p(14, FontWeight.w600).copyWith(letterSpacing: 0.3);

  // Special
  static TextStyle get priceLarge => _p(22, FontWeight.w700, AppColors.secondary);
  static TextStyle get appBarTitle => _p(18, FontWeight.w700, AppColors.textOnPrimary).copyWith(letterSpacing: 0.2);
}
