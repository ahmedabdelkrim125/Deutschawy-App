import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class AuthEmailChip extends StatelessWidget {
  const AuthEmailChip({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        email,
        textAlign: TextAlign.center,
        style: AppTextStyles.cardTitle(context).copyWith(fontSize: 16.sp),
      ),
    );
  }
}
