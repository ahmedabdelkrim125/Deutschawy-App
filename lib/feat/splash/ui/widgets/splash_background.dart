import 'package:flutter/material.dart';

import '../../../../core/const/app_images.dart';

class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final image = dark
        ? AppImages.backgroundSplashDark
        : AppImages.backgroundSplash;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(animation.value);
        return ClipRect(
          child: Opacity(
            opacity: t.clamp(0.0, 1.0).toDouble(),
            child: Transform.scale(
              scale: 1.18 - 0.18 * t,
              child: SizedBox.expand(
                child: Image.asset(image, fit: BoxFit.cover),
              ),
            ),
          ),
        );
      },
    );
  }
}
