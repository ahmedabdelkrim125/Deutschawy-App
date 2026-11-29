import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class OpportunityChip extends StatelessWidget {
  const OpportunityChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent.withValues(alpha: 0.14)
              : palette.card.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(100.r),
          border: Border.all(
            color: selected ? palette.accent : palette.border,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption(context).copyWith(
            fontSize: 13.sp,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? palette.text : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
