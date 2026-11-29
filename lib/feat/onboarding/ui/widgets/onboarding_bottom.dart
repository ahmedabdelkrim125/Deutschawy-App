import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_button.dart';
import '../../logic/onboarding_cubit.dart';
import 'onboarding_indicator.dart';

class OnboardingBottom extends StatelessWidget {
  const OnboardingBottom({
    super.key,
    required this.controller,
    required this.onNext,
  });

  final PageController controller;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<OnboardingCubit, int>(
      builder: (context, index) {
        final cubit = context.read<OnboardingCubit>();

        return Padding(
          padding: EdgeInsets.fromLTRB(24.w, 6.h, 24.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OnboardingIndicator(controller: controller, count: cubit.count),
              SizedBox(height: 24.h),
              AppButton(
                label: cubit.isLast ? strings.getStarted : strings.next,
                onPressed: onNext,
                variant: AppButtonVariant.outlined,
              ),
            ],
          ),
        );
      },
    );
  }
}
