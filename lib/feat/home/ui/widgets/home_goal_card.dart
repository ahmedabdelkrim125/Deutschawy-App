import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/home_data.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import 'home_progress_bar.dart';

class HomeGoalCard extends StatelessWidget {
  const HomeGoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(28.r);

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        const goalMinutes = HomeData.dailyMinutesGoal;
        final done = state.data.minutesOn(DateTime.now());
        final left = (goalMinutes - done).clamp(0, goalMinutes);
        final progress = (done / goalMinutes).clamp(0.0, 1.0).toDouble();
        final reached = done >= goalMinutes;

        return Container(
          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: radius,
            border: Border.all(color: palette.border),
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final imageWidth = (constraints.maxWidth * .34)
                    .clamp(88.r, 122.r)
                    .toDouble();
                final imageHeight = imageWidth * 1.17;
                return Stack(
                  children: [
                    PositionedDirectional(
                      end: 0,
                      bottom: 0,
                      width: imageWidth,
                      height: imageHeight,
                      child: IgnorePointer(
                        child: Image.asset(
                          AppImages.homeGoal,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        18.w,
                        18.h,
                        imageWidth * .76,
                        18.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.accent,
                                    borderRadius: BorderRadius.circular(100.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        SolarIconsOutline.target,
                                        size: 18.r,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 6.w),
                                      Flexible(
                                        child: Text(
                                          strings.goalToday,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              AppTextStyles.fieldLabel(
                                                context,
                                              ).copyWith(
                                                fontSize: 13.sp,
                                                color: Colors.white,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Container(
                                width: 48.r,
                                height: 48.r,
                                decoration: BoxDecoration(
                                  color: palette.accent.withValues(alpha: .10),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Icon(
                                  SolarIconsOutline.target,
                                  size: 27.r,
                                  color: palette.accent,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${strings.n(done)} / ${strings.n(goalMinutes)}',
                                    style: AppTextStyles.appName(
                                      context,
                                    ).copyWith(fontSize: 34.sp, height: 1.2),
                                  ),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                strings.goalUnit,
                                style: AppTextStyles.fieldLabel(
                                  context,
                                ).copyWith(fontSize: 14.sp),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          HomeProgressBar(
                            value: progress,
                            color: palette.accent,
                            height: 10.h,
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              Icon(
                                SolarIconsOutline.clockCircle,
                                size: 18.r,
                                color: palette.text,
                              ),
                              SizedBox(width: 6.w),
                              Expanded(
                                child: reached
                                    ? Text(
                                        strings.goalReached,
                                        style: AppTextStyles.caption(
                                          context,
                                        ).copyWith(fontSize: 12.sp),
                                      )
                                    : Text.rich(
                                        TextSpan(
                                          style: AppTextStyles.caption(
                                            context,
                                          ).copyWith(fontSize: 12.sp),
                                          children: [
                                            TextSpan(
                                              text: '${strings.goalLeftPre} ',
                                            ),
                                            TextSpan(
                                              text: strings.n(left),
                                              style: TextStyle(
                                                color: palette.accent,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            TextSpan(
                                              text: ' ${strings.goalLeftPost}',
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
