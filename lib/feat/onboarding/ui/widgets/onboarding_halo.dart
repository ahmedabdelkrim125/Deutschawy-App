import 'package:flutter/material.dart';

class OnboardingHalo extends StatelessWidget {
  const OnboardingHalo({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
          stops: const [0.35, 1],
        ),
      ),
    );
  }
}
