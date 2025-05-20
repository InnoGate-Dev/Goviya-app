import 'package:flutter/material.dart';
import 'colors.dart';

class AppTextStyles {
  static const heading = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static const subheading = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
    color: AppColors.textDark,
  );

  static const body = TextStyle(
    fontSize: 14.0,
    color: AppColors.textDark,
  );

  static const caption = TextStyle(
    fontSize: 12.0,
    color: AppColors.textLight,
  );
}