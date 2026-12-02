import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../vocabulary/logic/vocab_cubit.dart';
import '../../../vocabulary/logic/vocab_state.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class HomeQuickHub extends StatelessWidget {
  const HomeQuickHub({
    super.key,
    required this.onOpenWords,
    required this.onOpenWeek,
  });

  final VoidCallback onOpenWords;
  final VoidCallback onOpenWeek;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: BlocBuilder<VocabCubit, VocabState>(
                builder: (context, vocabState) {
                  final due = vocabState.dueEntries().length;
                  return _HubTile(
                    onTap: onOpenWords,
                    accent: palette.accent,
                    icon: SolarIconsBold.layersMinimalistic,
                    title: strings.homeAnkiDueTitle,
                    subtitle: due > 0
                        ? strings.homeAnkiDueSub(due)
                        : strings.homeAnkiAllCaughtUp,
                    badge: due > 0 ? strings.n(due) : null,
                  );
                },
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: BlocBuilder<HomeCubit, HomeState>(
                builder: (context, homeState) {
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final days = homeState.data.weekDays(now);
                  final mins = [
                    for (final d in days) homeState.data.minutesOn(d),
                  ];
                  final maxMin = mins.fold<int>(30, (m, v) => v > m ? v : m);

                  return Material(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(22.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22.r),
                      onTap: onOpenWeek,
                      child: Container(
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22.r),
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  SolarIconsBold.chart_2,
                                  size: 18.r,
                                  color: AppColors.success,
                                ),
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: Text(
                                    strings.homeWeeklyPulse,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.fieldLabel(
                                      context,
                                    ).copyWith(fontSize: 13.sp),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            SizedBox(
                              height: 36.h,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (var i = 0; i < 7; i++)
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 2.w,
                                        ),
                                        child: Container(
                                          height: mins[i] == 0
                                              ? 5.h
                                              : (mins[i] / maxMin) * 30.h + 5.h,
                                          decoration: BoxDecoration(
                                            color: mins[i] == 0
                                                ? palette.border
                                                : days[i] == today
                                                ? palette.accent
                                                : AppColors.gold,
                                            borderRadius: BorderRadius.circular(
                                              4.r,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.onTap,
    required this.accent,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
  });

  final VoidCallback onTap;
  final Color accent;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 34.r,
                    height: 34.r,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(11.r),
                    ),
                    child: Icon(icon, size: 18.r, color: accent),
                  ),
                  const Spacer(),
                  if (badge != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge!,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 10.h),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.fieldLabel(
                  context,
                ).copyWith(fontSize: 13.sp),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontSize: 11.sp, color: palette.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
