import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/home_data.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class HomeGoalCard extends StatelessWidget {
  const HomeGoalCard({super.key, this.onStartSession});

  final VoidCallback? onStartSession;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        const goalMinutes = HomeData.dailyMinutesGoal;
        final done = state.data.minutesOn(DateTime.now());
        final left = (goalMinutes - done).clamp(0, goalMinutes);
        final progress = (done / goalMinutes).clamp(0.0, 1.0).toDouble();
        final reached = done >= goalMinutes;

        return Container(
          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF23232C), const Color(0xFF191920)]
                  : [const Color(0xFF1D1D24), const Color(0xFF2D2326)],
            ),
            border: Border.all(
              color: isDark
                  ? palette.border
                  : AppColors.red.withValues(alpha: .28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.14),
                blurRadius: 24.r,
                offset: Offset(0, 10.h),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 11.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.red.withValues(alpha: .22),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.redLight.withValues(alpha: .45),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                SolarIconsBold.target,
                                size: 15.r,
                                color: AppColors.gold,
                              ),
                              SizedBox(width: 6.w),
                              Flexible(
                                child: Text(
                                  strings.goalToday,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption(context).copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                                  style: AppTextStyles.appName(context)
                                      .copyWith(
                                        fontSize: 32.sp,
                                        height: 1.15,
                                        color: Colors.white,
                                      ),
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              strings.goalUnit,
                              style: AppTextStyles.fieldLabel(context).copyWith(
                                fontSize: 13.sp,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          reached
                              ? strings.goalReached
                              : '${strings.goalLeftPre} ${strings.n(left)} ${strings.goalLeftPost}',
                          style: AppTextStyles.caption(
                            context,
                          ).copyWith(color: Colors.white70, fontSize: 12.sp),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 14.w),
                  _GoalRing(
                    progress: progress,
                    reached: reached,
                    label: strings.pct((progress * 100).round()),
                  ),
                ],
              ),
              if (onStartSession != null) ...[
                SizedBox(height: 16.h),
                Material(
                  color: AppColors.red,
                  borderRadius: BorderRadius.circular(16.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16.r),
                    onTap: onStartSession,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            SolarIconsBold.play,
                            size: 18.r,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8.w),
                          Flexible(
                            child: Text(
                              strings.startSession,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.fieldLabel(
                                context,
                              ).copyWith(color: Colors.white, fontSize: 14.sp),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _GoalRing extends StatelessWidget {
  const _GoalRing({
    required this.progress,
    required this.reached,
    required this.label,
  });

  final double progress;
  final bool reached;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ringColor = reached ? AppColors.success : AppColors.gold;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) => SizedBox(
        width: 86.r,
        height: 86.r,
        child: CustomPaint(
          painter: _RingPainter(
            progress: animated,
            color: ringColor,
            trackColor: Colors.white.withValues(alpha: .14),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (reached)
                  Icon(
                    Icons.check_rounded,
                    color: AppColors.success,
                    size: 22.r,
                  ),
                Text(
                  label,
                  style: AppTextStyles.fieldLabel(context).copyWith(
                    color: Colors.white,
                    fontSize: reached ? 12.sp : 15.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.10;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = trackColor,
    );
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
