import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import 'home_ui.dart';

class HomeStudySessionCard extends StatelessWidget {
  const HomeStudySessionCard({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(26.r);

    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: radius,
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.text.withValues(alpha: isDark ? .18 : .05),
            blurRadius: 20.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.sessionTitle,
                      style: AppTextStyles.cardTitle(context),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      strings.sessionSubtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                width: 84.r,
                height: 84.r,
                padding: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  color: palette.fieldFill,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: palette.border),
                ),
                child: Image.asset(
                  AppImages.homeBooksStack,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: HomeButton(
              label: strings.startSession,
              icon: SolarIconsBold.play,
              pill: true,
              onTap: onStart,
            ),
          ),
        ],
      ),
    );
  }
}
