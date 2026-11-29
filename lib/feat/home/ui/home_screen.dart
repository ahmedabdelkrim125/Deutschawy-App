import 'package:flutter/material.dart';

import '../../../core/const/app_images.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: AdaptiveContentWrapper(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 110.h),
            child: Column(
              children: [
                Row(
                  children: [
                    const Spacer(),
                    const LanguageButton(),
                    SizedBox(width: 10.w),
                    const ThemeToggleButton(),
                  ],
                ),
                const Spacer(),
                Image.asset(AppImages.logo, width: 110.r, height: 110.r),
                SizedBox(height: 24.h),
                Text(
                  strings.homeTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.onboardingTitle(context),
                ),
                SizedBox(height: 12.h),
                Text(
                  strings.homeWelcome,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.onboardingSubtitle(context),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
