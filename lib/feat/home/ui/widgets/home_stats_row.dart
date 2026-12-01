import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../vocabulary/logic/vocab_cubit.dart';
import '../../../vocabulary/logic/vocab_state.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class HomeStatsRow extends StatelessWidget {
  const HomeStatsRow({
    super.key,
    required this.onStreakTap,
    required this.onWordsTap,
    required this.onHoursTap,
  });

  final VoidCallback onStreakTap;
  final VoidCallback onWordsTap;
  final VoidCallback onHoursTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final now = DateTime.now();
        final data = state.data;
        final hours = double.parse(
          (data.weekMinutes(now) / 60).toStringAsFixed(1),
        );

        return BlocBuilder<VocabCubit, VocabState>(
          builder: (context, vocabState) => LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 390.w;
              final stats = [
                _Stat(
                  icon: SolarIconsBold.fire,
                  tint: const Color(0xFFFF7A3D),
                  value: strings.statStreakValue(data.streakAt(now)),
                  label: strings.statStreak,
                  onTap: onStreakTap,
                ),
                _Stat(
                  icon: SolarIconsBold.copy,
                  tint: AppColors.info,
                  value: vocabState.loading && vocabState.entries.isEmpty
                      ? '—'
                      : strings.n(vocabState.entries.length),
                  label: strings.statWordsLabel,
                  onTap: onWordsTap,
                ),
                _Stat(
                  icon: SolarIconsOutline.clockCircle,
                  tint: AppColors.success,
                  value: strings.statHoursValue(hours),
                  label: strings.statWeekHours,
                  onTap: onHoursTap,
                ),
              ];

              return Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
                child: compact
                    ? Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: [
                          for (final stat in stats)
                            SizedBox(
                              width: (constraints.maxWidth - 50.w) / 2,
                              child: stat,
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          for (
                            var index = 0;
                            index < stats.length;
                            index++
                          ) ...[
                            if (index > 0) SizedBox(width: 10.w),
                            Expanded(child: stats[index]),
                          ],
                        ],
                      ),
              );
            },
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.tint,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final radius = BorderRadius.circular(24.r);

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
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 6.w),
          child: Column(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tint.withValues(alpha: 0.16),
                ),
                child: Icon(icon, size: 24.r, color: tint),
              ),
              SizedBox(height: 8.h),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, a) => ScaleTransition(
                  scale: a,
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: Text(
                  value,
                  key: ValueKey(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.onboardingTitle(
                    context,
                  ).copyWith(fontSize: 20.sp, height: 1.2),
                ),
              ),
              SizedBox(height: 2.h),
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
