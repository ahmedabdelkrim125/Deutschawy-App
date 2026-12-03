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
import '../../../../core/widgets/app_button.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class StreakQuestSheet extends StatefulWidget {
  const StreakQuestSheet({super.key, required this.onStartSession});

  final VoidCallback onStartSession;

  @override
  State<StreakQuestSheet> createState() => _StreakQuestSheetState();
}

class _StreakQuestSheetState extends State<StreakQuestSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flame = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _flame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final data = state.data;
        final streak = data.streakAt(now);
        final best = math.max(data.bestStreak, streak);
        final shields = data.streakShields;
        final days = data.weekDays(now);
        final dayLetters = strings.dayLetters;

        final milestones = [
          (days: 3, title: strings.streakRankStarter, icon: '🔥'),
          (days: 7, title: strings.streakRankWeek, icon: '⚡'),
          (days: 14, title: strings.streakRankTwoWeeks, icon: '🌟'),
          (days: 30, title: strings.streakRankMonth, icon: '🏆'),
          (days: 60, title: strings.streakRankMaster, icon: '👑'),
          (days: 100, title: strings.streakRankEagle, icon: '🦅'),
        ];

        final nextMilestone = milestones.firstWhere(
          (m) => streak < m.days,
          orElse: () => milestones.last,
        );
        final progressToNext = (streak / nextMilestone.days).clamp(0.0, 1.0);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.r),
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    const Color(0xFFFF7A3D),
                    palette.accent,
                    if (isDark) const Color(0xFF3E1814) else AppColors.ink,
                  ],
                ),
              ),
              child: Row(
                children: [
                  AnimatedBuilder(
                    animation: _flame,
                    builder: (context, child) => Transform.scale(
                      scale: 0.96 + (_flame.value * 0.08),
                      child: child,
                    ),
                    child: Container(
                      width: 66.r,
                      height: 66.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .35),
                        ),
                      ),
                      child: Icon(
                        SolarIconsBold.fire,
                        size: 34.r,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.streakQuestTitle,
                          style: AppTextStyles.cardTitle(context).copyWith(
                            color: Colors.white,
                            fontSize: 19.sp,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          strings.statStreakValue(streak),
                          style: AppTextStyles.onboardingTitle(context).copyWith(
                            color: AppColors.gold,
                            fontSize: 26.sp,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          strings.streakQuestSub,
                          style: AppTextStyles.caption(context).copyWith(
                            color: Colors.white.withValues(alpha: .86),
                            fontSize: 11.5.sp,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: _StatPill(
                    icon: SolarIconsBold.cupStar,
                    color: AppColors.gold,
                    label: strings.streakBest,
                    value: strings.statStreakValue(best),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _StatPill(
                    icon: SolarIconsBold.shieldCheck,
                    color: AppColors.info,
                    label: strings.streakShields,
                    value: '${strings.n(shields)} / ${strings.n(3)}',
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              strings.streakWeekMap,
              style: AppTextStyles.fieldLabel(context),
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                for (var i = 0; i < 7; i++) ...[
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 36.r,
                          height: 36.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: data.minutesOn(days[i]) > 0
                                ? const Color(0xFFFF7A3D).withValues(alpha: .16)
                                : palette.surface,
                            border: Border.all(
                              color: data.minutesOn(days[i]) > 0
                                  ? const Color(0xFFFF7A3D)
                                  : palette.border,
                            ),
                          ),
                          child: Icon(
                            data.minutesOn(days[i]) > 0
                                ? SolarIconsBold.fire
                                : SolarIconsOutline.fire,
                            size: 18.r,
                            color: data.minutesOn(days[i]) > 0
                                ? const Color(0xFFFF7A3D)
                                : palette.hint,
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Text(
                          i < dayLetters.length ? dayLetters[i] : '',
                          style: AppTextStyles.caption(context).copyWith(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 18.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.streakMilestones,
                    style: AppTextStyles.fieldLabel(context),
                  ),
                ),
                Text(
                  '${strings.n(streak)} / ${strings.n(nextMilestone.days)}',
                  style: AppTextStyles.caption(context).copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progressToNext,
                minHeight: 7.h,
                color: const Color(0xFFFF7A3D),
                backgroundColor: palette.border,
              ),
            ),
            SizedBox(height: 12.h),
            for (final milestone in milestones)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: streak >= milestone.days
                        ? AppColors.success.withValues(alpha: .09)
                        : palette.surface,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: streak >= milestone.days
                          ? AppColors.success.withValues(alpha: .40)
                          : palette.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        milestone.icon,
                        style: TextStyle(fontSize: 20.sp),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              milestone.title,
                              style: AppTextStyles.fieldLabel(
                                context,
                              ).copyWith(fontSize: 13.5.sp),
                            ),
                            Text(
                              strings.streakDaysTarget(milestone.days),
                              style: AppTextStyles.caption(
                                context,
                              ).copyWith(fontSize: 11.5.sp),
                            ),
                          ],
                        ),
                      ),
                      if (streak >= milestone.days)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            strings.streakUnlocked,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        Icon(
                          SolarIconsOutline.lock,
                          size: 18.r,
                          color: palette.hint,
                        ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: 10.h),
            AppButton(
              label: strings.streakKeepGoing,
              leadingIcon: SolarIconsBold.play,
              onPressed: () {
                Navigator.of(context).pop();
                widget.onStartSession();
              },
            ),
          ],
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(icon, size: 19.r, color: color),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.fieldLabel(
                    context,
                  ).copyWith(fontSize: 13.5.sp),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 10.5.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
