import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class HomeProgressBar extends StatelessWidget {
  const HomeProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height,
  });

  final double value;

  final Color? color;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(100.r),
      child: Container(
        height: height ?? 8.h,
        color: palette.border,
        alignment: AlignmentDirectional.centerStart,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: value.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) {
            return FractionallySizedBox(
              widthFactor: v,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color ?? palette.accent,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: const SizedBox.expand(),
              ),
            );
          },
        ),
      ),
    );
  }
}
