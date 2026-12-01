import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/badge_model.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class HomeBadgeCard extends StatelessWidget {
  const HomeBadgeCard({super.key, required this.onAll});

  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(26.r);

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final badges = state.data.badges;
        final latest = badges.isEmpty ? null : BadgeModel.byId(badges.last);

        return Container(
          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: palette.border),
            color: palette.card,
            boxShadow: [
              BoxShadow(
                color: palette.text.withValues(alpha: isDark ? 0.18 : 0.05),
                blurRadius: 20.r,
                offset: Offset(0, 8.h),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: InkWell(
              onTap: onAll,
              child: Padding(
                padding: EdgeInsets.all(16.r),
                child: Row(
                  children: [
                    Container(
                      width: 76.r,
                      height: 76.r,
                      padding: EdgeInsets.all(4.r),
                      decoration: BoxDecoration(
                        color: palette.fieldFill,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: palette.border),
                      ),
                      child: Image.asset(
                        AppImages.homeMedal,
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (latest != null)
                            Text(
                              strings.lastBadge,
                              style: AppTextStyles.caption(context).copyWith(
                                fontSize: 11.sp,
                                color: palette.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          Text(
                            latest == null
                                ? strings.noBadgesTitle
                                : strings.badgeTitle(latest.id),
                            style: AppTextStyles.onboardingTitle(
                              context,
                            ).copyWith(fontSize: 20.sp, height: 1.3),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            latest == null
                                ? strings.noBadgesHint
                                : strings.badgeDesc(latest.id),
                            style: AppTextStyles.caption(
                              context,
                            ).copyWith(fontSize: 13.sp, height: 1.6),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 62.r,
                              height: 62.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: palette.text.withValues(alpha: 0.08),
                              ),
                              child: Icon(
                                latest == null
                                    ? SolarIconsBold.lock
                                    : latest.icon,
                                size: 30.r,
                                color: latest == null
                                    ? palette.text
                                    : palette.gold,
                              ),
                            ),
                            PositionedDirectional(
                              end: -2.r,
                              bottom: -2.r,
                              child: Container(
                                width: 22.r,
                                height: 22.r,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.gold,
                                ),
                                child: Icon(
                                  SolarIconsBold.star,
                                  size: 13.r,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Material(
                          color: AppColors.gold,
                          shape: const StadiumBorder(),
                          child: InkWell(
                            customBorder: const StadiumBorder(),
                            onTap: onAll,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 9.h,
                              ),
                              child: Text(
                                strings.allBadges,
                                style: AppTextStyles.fieldLabel(context)
                                    .copyWith(
                                      fontSize: 13.sp,
                                      color: AppColors.ink,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
