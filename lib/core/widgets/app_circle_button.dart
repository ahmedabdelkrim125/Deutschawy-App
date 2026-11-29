import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';

class AppCircleButton extends StatelessWidget {
  const AppCircleButton({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Material(
      color: palette.card,
      shape: CircleBorder(side: BorderSide(color: palette.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44.r,
          height: 44.r,
          child: Center(child: child),
        ),
      ),
    );
  }
}
