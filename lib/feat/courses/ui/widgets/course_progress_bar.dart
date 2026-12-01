import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class CourseProgressBar extends StatelessWidget {
  const CourseProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99.r),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0).toDouble(),
        minHeight: 7.h,
        color: palette.accent,
        backgroundColor: AppColors.redPale,
      ),
    );
  }
}
