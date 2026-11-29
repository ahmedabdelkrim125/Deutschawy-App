import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/utils/responsive_extension.dart';

class AuthIconBadge extends StatelessWidget {
  const AuthIconBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.elasticOut,
      builder: (context, t, child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0).toDouble(),
          child: Transform.scale(scale: t, child: child),
        );
      },
      child: Container(
        width: 96.r,
        height: 96.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.gold,
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.4),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Icon(icon, size: 44.r, color: AppColors.ink),
      ),
    );
  }
}
