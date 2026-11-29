import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class SplashTitle extends StatelessWidget {
  const SplashTitle({super.key, required this.animation});

  final Animation<double> animation;

  static const List<double> _stops = [0, 0.3333, 0.3333, 0.6666, 0.6666, 1];

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final style = AppTextStyles.appName(context).copyWith(color: Colors.white);
    final direction = Directionality.of(context);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final v = animation.value;
        final reveal = const Interval(
          0.4,
          0.72,
          curve: Curves.easeOutCubic,
        ).transform(v);
        final ignite = const Interval(
          0.62,
          0.9,
          curve: Curves.easeInOut,
        ).transform(v);
        final blur = 10 * (1 - reveal);

        final first = palette.text;
        final second = Color.lerp(palette.text, palette.accent, ignite)!;
        final third = Color.lerp(palette.text, palette.gold, ignite)!;

        Widget title = ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [first, first, second, second, third, third],
              stops: _stops,
            ).createShader(bounds, textDirection: direction);
          },
          child: Text(
            '${strings.appNamePrefix}${strings.appNameAccent}',
            textAlign: TextAlign.center,
            style: style,
          ),
        );

        if (blur > 0.2) {
          title = ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: title,
          );
        }

        return Opacity(
          opacity: reveal.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(0, 26.h * (1 - reveal)),
            child: title,
          ),
        );
      },
    );
  }
}
