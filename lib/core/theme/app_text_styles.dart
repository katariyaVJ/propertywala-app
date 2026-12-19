import 'package:flutter/material.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

class AppTextStyles {
  static TextStyle h1(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: w * 0.065,
      fontWeight: FontWeight.bold,
      color: AppColors.textPrimary,
      letterSpacing: -0.5,
    );
  }

  static TextStyle h2(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: w * 0.052,
      fontWeight: FontWeight.bold,
      color: AppColors.textPrimary,
    );
  }

  static TextStyle h3(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: w * 0.044,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
  }

  static TextStyle body(BuildContext context, {Color? color, FontWeight? weight}) {
    final w = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: w * 0.038,
      fontWeight: weight ?? FontWeight.normal,
      color: color ?? AppColors.textPrimary,
      height: 1.4,
    );
  }

  static TextStyle caption(BuildContext context, {Color? color}) {
    final w = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: w * 0.031,
      fontWeight: FontWeight.normal,
      color: color ?? AppColors.textSecondary,
    );
  }

  static TextStyle price(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: w * 0.056,
      fontWeight: FontWeight.bold,
      color: AppColors.primary,
    );
  }
}
