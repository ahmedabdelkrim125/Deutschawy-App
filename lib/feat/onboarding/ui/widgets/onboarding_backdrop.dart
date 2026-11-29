import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../logic/page_controller_extension.dart';

class OnboardingBackdrop extends StatelessWidget {
  const OnboardingBackdrop({super.key, required this.controller});

  final PageController controller;

  static const List<Color> _first = [
    AppColors.gold,
    AppColors.red,
    AppColors.gold,
  ];

  static const List<Color> _second = [
    AppColors.red,
    AppColors.gold,
    AppColors.red,
  ];

  static Color _blend(List<Color> colors, double page) {
    final p = page.clamp(0.0, (colors.length - 1).toDouble()).toDouble();
    final i = p.floor();
    final j = math.min(i + 1, colors.length - 1);
    return Color.lerp(colors[i], colors[j], p - i)!;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final alpha = dark ? 0.22 : 0.34;
    final size = MediaQuery.sizeOf(context);
    final blob = size.width * 1.05;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final page = controller.value;
          final first = _blend(_first, page).withValues(alpha: alpha);
          final second = _blend(_second, page).withValues(alpha: alpha);

          return Stack(
            children: [
              PositionedDirectional(
                top: -blob * 0.35,
                start: -blob * 0.25 - page * blob * 0.18,
                child: _Blob(size: blob, color: first),
              ),
              PositionedDirectional(
                bottom: -blob * 0.3 + math.sin(page * math.pi) * blob * 0.06,
                end: -blob * 0.35 + page * blob * 0.16,
                child: _Blob(size: blob * 0.9, color: second),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}
