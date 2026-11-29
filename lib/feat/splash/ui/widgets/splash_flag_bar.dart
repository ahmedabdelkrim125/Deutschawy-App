import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class SplashFlagBar extends StatelessWidget {
  const SplashFlagBar({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final colors = [palette.text, palette.accent, palette.gold];

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final grow = const Interval(
          0.72,
          1.0,
          curve: Curves.easeOutCubic,
        ).transform(animation.value);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final color in colors)
              Container(
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: 26.w * grow,
                height: 5.h,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
          ],
        );
      },
    );
  }
}
