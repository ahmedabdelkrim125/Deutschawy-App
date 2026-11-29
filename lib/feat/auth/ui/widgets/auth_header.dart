import 'package:flutter/material.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/responsive_extension.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(AppImages.logo, width: 110.r, height: 110.r),
        SizedBox(height: 24.h),
        Text(
          strings.authTitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.onboardingTitle(context),
        ),
        SizedBox(height: 12.h),
        Text(
          strings.authSubtitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.onboardingSubtitle(context),
        ),
      ],
    );
  }
}
