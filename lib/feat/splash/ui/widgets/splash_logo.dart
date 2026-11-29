import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_images.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final size = 140.r;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final v = animation.value;
        final pop = const Interval(
          0.05,
          0.42,
          curve: Curves.easeOutBack,
        ).transform(v);
        final fade = const Interval(
          0.05,
          0.25,
          curve: Curves.easeOut,
        ).transform(v);
        final glow = const Interval(
          0.1,
          0.5,
          curve: Curves.easeOut,
        ).transform(v);
        final ring = const Interval(
          0.25,
          0.85,
          curve: Curves.easeOutCubic,
        ).transform(v);
        final shine = const Interval(
          0.42,
          0.78,
          curve: Curves.easeInOut,
        ).transform(v);
        final ringSize = size * (0.9 + 0.7 * ring);
        final shineX = -1.2 + 3.4 * shine;

        return SizedBox(
          width: size * 1.7,
          height: size * 1.7,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: (glow * 0.9).clamp(0.0, 1.0).toDouble(),
                child: Container(
                  width: size * 1.6,
                  height: size * 1.6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        palette.gold.withValues(alpha: 0.32),
                        AppColors.red.withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
              ),
              Opacity(
                opacity: (math.sin(math.pi * ring) * 0.5)
                    .clamp(0.0, 1.0)
                    .toDouble(),
                child: Container(
                  width: ringSize,
                  height: ringSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: palette.accent.withValues(alpha: 0.7),
                      width: 1.6,
                    ),
                  ),
                ),
              ),
              Opacity(
                opacity: fade.clamp(0.0, 1.0).toDouble(),
                child: Transform.rotate(
                  angle: (1 - pop) * -0.35,
                  child: Transform.scale(
                    scale: 0.5 + 0.5 * pop,
                    child: ShaderMask(
                      blendMode: BlendMode.srcATop,
                      shaderCallback: (rect) {
                        return LinearGradient(
                          begin: Alignment(shineX - 0.7, -0.5),
                          end: Alignment(shineX + 0.7, 0.5),
                          colors: [
                            Colors.white.withValues(alpha: 0),
                            Colors.white.withValues(alpha: 0.6),
                            Colors.white.withValues(alpha: 0),
                          ],
                        ).createShader(rect);
                      },
                      child: Image.asset(
                        AppImages.logo,
                        width: size,
                        height: size,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
