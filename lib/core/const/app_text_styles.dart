import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String font = 'IBMPlexArabic';

  static TextStyle _style({
    required double size,
    required FontWeight weight,
    required Color color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: font,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
    );
  }

  static TextStyle appName(BuildContext context) => _style(
    size: 40.sp,
    weight: FontWeight.w800,
    height: 1.25,
    color: context.colors.text,
  );

  static TextStyle onboardingTitle(BuildContext context) => _style(
    size: 28.sp,
    weight: FontWeight.w800,
    height: 1.35,
    color: context.colors.text,
  );

  static TextStyle onboardingSubtitle(BuildContext context) => _style(
    size: 15.sp,
    weight: FontWeight.w500,
    height: 1.8,
    color: context.colors.textSecondary,
  );

  static TextStyle skip(BuildContext context) => _style(
    size: 14.sp,
    weight: FontWeight.w600,
    color: context.colors.textSecondary,
  );

  static TextStyle menuItem(BuildContext context) =>
      _style(size: 15.sp, weight: FontWeight.w500, color: context.colors.text);

  static TextStyle buttonLabel(BuildContext context) => _style(
    size: 17.sp,
    weight: FontWeight.w700,
    color: context.colors.onPrimary,
  );

  static TextStyle cardTitle(BuildContext context) =>
      _style(size: 20.sp, weight: FontWeight.w700, color: context.colors.text);

  static TextStyle caption(BuildContext context) => _style(
    size: 14.sp,
    weight: FontWeight.w400,
    color: context.colors.textSecondary,
  );

  static TextStyle link(BuildContext context) =>
      _style(size: 14.sp, weight: FontWeight.w700, color: context.colors.link);

  static TextStyle fieldLabel(BuildContext context) =>
      _style(size: 14.sp, weight: FontWeight.w700, color: context.colors.text);

  static TextStyle fieldText(BuildContext context) =>
      _style(size: 15.sp, weight: FontWeight.w400, color: context.colors.text);

  static TextStyle fieldHint(BuildContext context) =>
      _style(size: 15.sp, weight: FontWeight.w400, color: context.colors.hint);

  static TextStyle fieldError(BuildContext context) =>
      _style(size: 12.sp, weight: FontWeight.w400, color: context.colors.error);
}
