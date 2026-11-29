import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../logic/onboarding_cubit.dart';

class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({super.key, required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
      child: Row(
        children: [
          const LanguageButton(),
          SizedBox(width: 10.w),
          const ThemeToggleButton(),
          SizedBox(width: 6.w),
          BlocBuilder<OnboardingCubit, int>(
            builder: (context, index) {
              final hidden = context.read<OnboardingCubit>().isLast;
              return AnimatedOpacity(
                opacity: hidden ? 0 : 1,
                duration: const Duration(milliseconds: 250),
                child: IgnorePointer(
                  ignoring: hidden,
                  child: TextButton(
                    onPressed: onSkip,
                    child: Text(
                      strings.skip,
                      style: AppTextStyles.skip(context),
                    ),
                  ),
                ),
              );
            },
          ),
          const Spacer(),
          Image.asset(AppImages.logo, width: 40.r, height: 40.r),
        ],
      ),
    );
  }
}
