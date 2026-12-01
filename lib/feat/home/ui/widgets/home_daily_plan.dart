import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/home_data.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import 'home_section_title.dart';
import 'home_ui.dart';

class HomeDailyPlan extends StatelessWidget {
  const HomeDailyPlan({
    super.key,
    required this.onReview,
    required this.onLecture,
    required this.onQuiz,
  });

  final VoidCallback onReview;
  final VoidCallback onLecture;
  final VoidCallback onQuiz;

  void _done(BuildContext context) =>
      homeToast(context, context.strings.taskDoneHint);

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final now = DateTime.now();
        final data = state.data;
        final reviewDone = data.reviewedAt(now) >= HomeData.reviewGoal;
        final lectureDone = data.lectureDoneAt(now);
        final quizDone = data.quizDoneAt(now);
        final doneCount = [
          reviewDone,
          lectureDone,
          quizDone,
        ].where((e) => e).length;
        final minutes =
            data.continueCourse?.lectureMinutes ?? HomeData.dailyMinutesGoal;

        final palette = context.colors;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final radius = BorderRadius.circular(26.r);

        return Column(
          children: [
            HomeSectionTitle(title: strings.planTitle),
            Container(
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
                    final width = constraints.maxWidth;
                    return Stack(
                      children: [
                        PositionedDirectional(
                          end: 6.w,
                          top: 0,
                          bottom: 0,
                          width: width * 0.30,
                          child: Image.asset(
                            AppImages.homeBooksStack,
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            14.w,
                            8.h,
                            width * 0.32,
                            8.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Task(
                                label: strings.taskReview(HomeData.reviewGoal),
                                done: reviewDone,
                                onTap: reviewDone
                                    ? () => _done(context)
                                    : onReview,
                              ),
                              Divider(height: 1, color: palette.border),
                              _Task(
                                label: strings.taskLecture(minutes),
                                done: lectureDone,
                                onTap: lectureDone
                                    ? () => _done(context)
                                    : onLecture,
                              ),
                              Divider(height: 1, color: palette.border),
                              _Task(
                                label: strings.taskQuiz,
                                done: quizDone,
                                onTap: quizDone ? () => _done(context) : onQuiz,
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                                alignment: Alignment.topCenter,
                                child: doneCount == 3
                                    ? Padding(
                                        padding: EdgeInsets.only(
                                          top: 8.h,
                                          bottom: 4.h,
                                        ),
                                        child: Text(
                                          strings.planAllDone,
                                          style: AppTextStyles.caption(context)
                                              .copyWith(
                                                color: palette.accent,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      )
                                    : const SizedBox(width: double.infinity),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Task extends StatelessWidget {
  const _Task({required this.label, required this.done, required this.onTap});

  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 26.r,
              height: 26.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? palette.primary : Colors.transparent,
                border: Border.all(
                  color: done ? palette.primary : palette.border,
                  width: 1.6,
                ),
              ),
              child: done
                  ? Icon(
                      Icons.check_rounded,
                      size: 16.r,
                      color: palette.onPrimary,
                    )
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: AppTextStyles.fieldText(context).copyWith(
                  color: done ? palette.hint : palette.text,
                  decoration: done ? TextDecoration.lineThrough : null,
                  decorationColor: palette.hint,
                ),
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
