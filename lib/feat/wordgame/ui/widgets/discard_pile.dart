import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/theme/app_palette.dart';

class DiscardPile extends StatelessWidget {
  const DiscardPile({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final shown = count > 6 ? 6 : count;
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < shown; i++)
            Transform.rotate(
              angle: math.sin(i * 2.3 + 1) * 0.5,
              child: Container(
                width: 34,
                height: 46,
                decoration: BoxDecoration(
                  color: i.isEven ? palette.card : palette.surface,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: i == shown - 1 ? AppColors.gold : palette.border,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
