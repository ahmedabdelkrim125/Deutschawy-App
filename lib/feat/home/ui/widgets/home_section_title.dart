import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 12.h),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: (subtitle == null ? 24 : 42).h,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(100.r),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.onboardingTitle(
                    context,
                  ).copyWith(fontSize: 22.sp, height: 1.3),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontSize: 13.sp),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
