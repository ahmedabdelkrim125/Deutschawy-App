import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/utils/responsive_extension.dart';

class OnboardingText extends StatelessWidget {
  const OnboardingText({
    super.key,
    required this.title,
    required this.subtitle,
    required this.offset,
  });

  final String title;
  final String subtitle;
  final double offset;

  @override
  Widget build(BuildContext context) {
    final distance = offset.abs().clamp(0.0, 1.0).toDouble();
    final titleOpacity = (1 - distance * 1.6).clamp(0.0, 1.0).toDouble();
    final subtitleOpacity = (1 - distance * 2.4).clamp(0.0, 1.0).toDouble();
    final titleDy = distance * 34.h;
    final subtitleDy = distance * 62.h;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: titleOpacity,
            child: Transform.translate(
              offset: Offset(0, titleDy),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.onboardingTitle(context),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Opacity(
            opacity: subtitleOpacity,
            child: Transform.translate(
              offset: Offset(0, subtitleDy),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.onboardingSubtitle(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
