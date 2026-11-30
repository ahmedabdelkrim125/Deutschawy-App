import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class HomeProgressBar extends StatelessWidget {
  const HomeProgressBar({super.key, required this.value, this.flag = false});

  final double value;

  /// Use the German-flag gradient (black / red / gold) for the filled part.
  final bool flag;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(100.r),
      child: Container(
        height: 8.h,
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
                  color: flag ? null : palette.text,
                  gradient: flag
                      ? const LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: [
                            AppColors.ink,
                            AppColors.ink,
                            AppColors.red,
                            AppColors.gold,
                          ],
                          stops: [0, 0.4, 0.7, 1],
                        )
                      : null,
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
