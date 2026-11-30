import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import 'home_card.dart';

class HomeWeekChart extends StatefulWidget {
  const HomeWeekChart({super.key});

  @override
  State<HomeWeekChart> createState() => _HomeWeekChartState();
}

class _HomeWeekChartState extends State<HomeWeekChart> {
  static const double _minScale = 60;

  int? _selected;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final letters = strings.dayLetters;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final data = state.data;
        final days = data.weekDays(now);
        final minutes = [for (final d in days) data.minutesOn(d)];
        final maxMinutes = minutes.fold<double>(
          _minScale,
          (m, v) => v > m ? v.toDouble() : m,
        );
        final chartHeight = 118.h;

        return HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.thisWeek,
                      style: AppTextStyles.cardTitle(context),
                    ),
                  ),
                  Text(
                    strings.weekHours(
                      double.parse(
                        (data.weekMinutes(now) / 60).toStringAsFixed(1),
                      ),
                    ),
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontSize: 12.sp),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              SizedBox(
                height: chartHeight + 44.h,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(
                            () => _selected = _selected == i ? null : i,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AnimatedOpacity(
                                duration: const Duration(milliseconds: 200),
                                opacity: _selected == i ? 1 : 0,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 4.h),
                                  child: Text(
                                    minutes[i] == 0
                                        ? strings.noStudy
                                        : strings.dayMinutes(minutes[i]),
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.visible,
                                    style: AppTextStyles.caption(context)
                                        .copyWith(
                                          fontSize: 10.sp,
                                          color: palette.text,
                                        ),
                                  ),
                                ),
                              ),
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  end: minutes[i] == 0
                                      ? 6.h
                                      : (minutes[i] / maxMinutes) *
                                                (chartHeight - 20.h) +
                                            6.h,
                                ),
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOutCubic,
                                builder: (context, h, _) {
                                  final isToday = days[i] == today;
                                  final empty = minutes[i] == 0;
                                  return Container(
                                    width: 22.w,
                                    height: h,
                                    decoration: BoxDecoration(
                                      color: empty
                                          ? palette.border
                                          : isToday
                                          ? AppColors.red
                                          : AppColors.gold,
                                      borderRadius: BorderRadius.circular(8.r),
                                      border: _selected == i
                                          ? Border.all(
                                              color: palette.text,
                                              width: 1.4,
                                            )
                                          : null,
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                letters[i],
                                style: AppTextStyles.caption(context).copyWith(
                                  fontSize: 12.sp,
                                  color: days[i] == today
                                      ? palette.accent
                                      : palette.textSecondary,
                                  fontWeight: days[i] == today
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
