import 'package:flutter/material.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/onboarding_item.dart';
import '../../logic/page_controller_extension.dart';
import 'onboarding_illustration.dart';
import 'onboarding_text.dart';

class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({
    super.key,
    required this.item,
    required this.index,
    required this.controller,
    required this.float,
  });

  final OnboardingItem item;
  final int index;
  final PageController controller;
  final Animation<double> float;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return AnimatedBuilder(
      animation: Listenable.merge([controller, float]),
      builder: (context, _) {
        final offset = index - controller.value;

        return Column(
          children: [
            Expanded(
              child: OnboardingIllustration(
                image: item.image,
                offset: offset,
                float: float.value,
              ),
            ),
            SizedBox(height: 18.h),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: 170.h),
              child: OnboardingText(
                title: item.title(strings),
                subtitle: item.subtitle(strings),
                offset: offset,
              ),
            ),
            SizedBox(height: 8.h),
          ],
        );
      },
    );
  }
}
