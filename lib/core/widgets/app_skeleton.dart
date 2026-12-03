import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';

/// Shared Skeletonizer wrapper matching the app's palette and safe for tests.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    required this.child,
    this.enabled = true,
    this.color,
  });

  final Widget child;
  final bool enabled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Skeletonizer(
      enabled: enabled,
      effect: SolidColorEffect(color: color ?? palette.border),
      child: child,
    );
  }
}

/// Compact skeletonized chip/button indicator using [Skeletonizer].
class SkeletonLabel extends StatelessWidget {
  const SkeletonLabel({
    super.key,
    required this.text,
    this.color,
    this.style,
  });

  final String text;
  final Color? color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Skeletonizer(
      enabled: true,
      effect: SolidColorEffect(
        color: color ?? palette.border,
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}

/// Compact inline skeleton pill for chips and icon buttons while loading.
class SkeletonPill extends StatelessWidget {
  const SkeletonPill({
    super.key,
    this.width = 18,
    this.height = 14,
    this.color,
  });

  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Skeletonizer(
      enabled: true,
      effect: SolidColorEffect(color: color ?? palette.border),
      child: Bone.text(
        width: width.r,
        fontSize: height.r,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}
