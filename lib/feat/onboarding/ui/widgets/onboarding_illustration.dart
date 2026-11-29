import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.image,
    required this.offset,
    required this.float,
  });

  final String image;
  final double offset;
  final double float;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final width = MediaQuery.sizeOf(context).width;
    final distance = offset.abs().clamp(0.0, 1.0).toDouble();
    final bob = math.sin(float * 2 * math.pi);
    final scale = 1 - 0.3 * distance;
    final opacity = (1 - distance * 1.4).clamp(0.0, 1.0).toDouble();
    final dx = -offset * width * 0.3;

    return Opacity(
      opacity: opacity,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Transform.translate(
                offset: Offset(dx, bob * 8.h - distance * 24.h),
                child: Transform.scale(
                  scale: scale,
                  child: Image.asset(
                    image,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Container(
            width: 150.w * (1 + 0.12 * bob) * scale,
            height: 12.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40.r),
              color: palette.text.withValues(alpha: 0.08),
            ),
          ),
        ],
      ),
    );
  }
}
