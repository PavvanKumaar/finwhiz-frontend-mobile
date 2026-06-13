import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const _family = 'Inter';

  static TextStyle display({Color color = AppColors.text}) => TextStyle(
        fontFamily: _family,
        fontSize: 34,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle headline({Color color = AppColors.text}) => TextStyle(
        fontFamily: _family,
        fontSize: 28,
        height: 1.15,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle title({Color color = AppColors.text}) => TextStyle(
        fontFamily: _family,
        fontSize: 20,
        height: 1.25,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle subtitle({Color color = AppColors.text}) => TextStyle(
        fontFamily: _family,
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle body({Color color = AppColors.textSoft}) => TextStyle(
        fontFamily: _family,
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyStrong({Color color = AppColors.text}) => TextStyle(
        fontFamily: _family,
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle caption({Color color = AppColors.textMuted}) => TextStyle(
        fontFamily: _family,
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle tiny({Color color = AppColors.textMuted}) => TextStyle(
        fontFamily: _family,
        fontSize: 10,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: color,
      );
}
