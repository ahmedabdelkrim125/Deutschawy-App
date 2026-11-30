import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class HomeStatsRow extends StatelessWidget {
  const HomeStatsRow({
    super.key,
    required this.onStreakTap,
    required this.onHoursTap,
    required this.onBadgesTap,
  });

  final VoidCallback onStreakTap;
  final VoidCallback onHoursTap;
  final VoidCallback onBadgesTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final now = DateTime.now();
        final data = state.data;
        final hours = data.weekMinutes(now) / 60;

        return Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
          child: Row(
            children: [
              Expanded(
                child: _Stat(
                  value: strings.n(data.streakAt(now)),
                  label: strings.statStreak,
                  color: palette.accent,
                  onTap: onStreakTap,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _Stat(
                  value: strings.hours(double.parse(hours.toStringAsFixed(1))),
                  label: strings.statWeekHours,
                  color: palette.text,
                  onTap: onHoursTap,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _Stat(
                  value: strings.n(data.badges.length),
                  label: strings.statBadges,
                  color: palette.text,
                  onTap: onBadgesTap,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String value;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final radius = BorderRadius.circular(22.r);

    return Material(
      color: palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 6.w),
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, a) => ScaleTransition(
                  scale: a,
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: Text(
                  value,
                  key: ValueKey(value),
                  style: AppTextStyles.onboardingTitle(
                    context,
                  ).copyWith(fontSize: 26.sp, color: color, height: 1.2),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption(context).copyWith(fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
