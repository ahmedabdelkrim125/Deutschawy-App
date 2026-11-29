import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/utils/responsive_extension.dart';

class OpportunitiesHeader extends StatelessWidget {
  const OpportunitiesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.opportunitiesTitle,
            style: AppTextStyles.onboardingTitle(
              context,
            ).copyWith(fontSize: 24.sp),
          ),
          SizedBox(height: 6.h),
          Text(
            strings.opportunitiesSubtitle,
            style: AppTextStyles.caption(context).copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}
