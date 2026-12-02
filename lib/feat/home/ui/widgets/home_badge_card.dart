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
        final totalBadges = BadgeModel.all.length;

        return Container(
          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: AppColors.gold.withValues(alpha: isDark ? .28 : .42),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.gold.withValues(alpha: isDark ? .12 : .14),
                palette.card,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: palette.text.withValues(alpha: isDark ? 0.16 : 0.04),
                blurRadius: 18.r,
                offset: Offset(0, 6.h),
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
                      width: 66.r,
                      height: 66.r,
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: .4),
                        ),
                      ),
                      child: Image.asset(
                        AppImages.homeMedal,
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 3.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withValues(alpha: .22),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${strings.n(badges.length)} / ${strings.n(totalBadges)}',
                                  style: AppTextStyles.caption(context).copyWith(
                                    fontSize: 10.sp,
                                    color: isDark
                                        ? AppColors.gold
                                        : AppColors.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (latest != null) ...[
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: Text(
                                    strings.lastBadge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption(context)
                                        .copyWith(
                                          fontSize: 11.sp,
                                          color: palette.accent,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            latest == null
                                ? strings.noBadgesTitle
                                : strings.badgeTitle(latest.id),
                            style: AppTextStyles.onboardingTitle(
                              context,
                            ).copyWith(fontSize: 18.sp, height: 1.3),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            latest == null
                                ? strings.noBadgesHint
                                : strings.badgeDesc(latest.id),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption(
                              context,
                            ).copyWith(fontSize: 12.sp, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      width: 38.r,
                      height: 38.r,
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        SolarIconsOutline.altArrowLeft,
                        size: 18.r,
                        color: AppColors.ink,
                      ),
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
