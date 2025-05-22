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


class ForgetPass {
static const TextStyle heading = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.w600,
  color: ForgetPassColor.textPrimary,
);

static const TextStyle subheading = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: ForgetPassColor.textSecondary,
  height: 1.4,
);

static const TextStyle buttonText = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: Colors.white,
);

static const TextStyle linkText = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  color: ForgetPassColor.linkColor,
);

static const TextStyle inputText = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: ForgetPassColor.textPrimary,
);

static const TextStyle inputHint = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: ForgetPassColor.textPlaceholder,
);

static const TextStyle otpText = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.w600,
  color: ForgetPassColor.textPrimary,
);
}