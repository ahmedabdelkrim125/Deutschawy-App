import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../logic/page_controller_extension.dart';

class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({
    super.key,
    required this.controller,
    required this.count,
  });

  final PageController controller;
  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final page = controller.value;

        return Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: List.generate(count, (i) {
            final t = (1 - (page - i).abs()).clamp(0.0, 1.0).toDouble();
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              width: 8.w + 28.w * t,
              height: 8.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                color: Color.lerp(palette.border, palette.accent, t),
              ),
            );
          }),
        );
      },
    );
  }
}
