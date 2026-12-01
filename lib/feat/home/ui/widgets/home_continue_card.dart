import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../courses/data/models/course_track.dart';
import '../../../courses/logic/courses_cubit.dart';
import '../../../courses/logic/courses_state.dart';
import 'home_progress_bar.dart';
import 'home_section_title.dart';

class HomeContinueCard extends StatelessWidget {
  const HomeContinueCard({
    super.key,
    required this.onContinue,
    required this.onAddCourse,
    required this.onOpenCourses,
  });

  final void Function(String courseId) onContinue;
  final VoidCallback onAddCourse;
  final VoidCallback onOpenCourses;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(26.r);

    return BlocBuilder<CoursesCubit, CoursesState>(
      builder: (context, state) {
        CourseTrack? course;
        for (final item in state.courses) {
          if (item.hasProgress && item.completedLessons < item.totalLessons) {
            course = item;
            break;
          }
        }
        for (final item in state.courses) {
          if (course != null) break;
          if (item.totalLessons == 0 ||
              item.completedLessons < item.totalLessons) {
            course = item;
            break;
          }
        }
        final allDone = course == null && state.courses.isNotEmpty;
        course ??= state.courses.isEmpty ? null : state.courses.last;
        final currentCourse = course;
        final title =
            currentCourse?.title ??
            (state.loaded ? strings.noCourseTitle : strings.loadingCourses);
        final description = currentCourse == null
            ? state.error ?? strings.noCourseSub
            : currentCourse.totalLessons == 0
            ? currentCourse.subtitle
            : strings.courseProgressSummary(
                currentCourse.completedLessons,
                currentCourse.totalLessons,
                currentCourse.progress.round(),
              );
        final progress = currentCourse?.progress ?? 0.0;
        final buttonLabel = currentCourse == null
            ? (state.loaded ? strings.addCourse : strings.loadingCourses)
            : allDone
            ? strings.viewCourses
            : strings.continueLearning;

        return Column(
          children: [
            HomeSectionTitle(title: strings.continueFrom),
            Container(
              margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
              padding: EdgeInsets.all(18.r),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 68.r,
                        height: 68.r,
                        decoration: BoxDecoration(
                          color: palette.accent.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(4.r),
                          child: Image.asset(
                            AppImages.homeCourseBook,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.onboardingTitle(
                                context,
                              ).copyWith(fontSize: 18.sp, height: 1.3),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption(
                                context,
                              ).copyWith(fontSize: 12.sp, height: 1.45),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (currentCourse != null &&
                      currentCourse.totalLessons > 0) ...[
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: HomeProgressBar(
                            value: progress,
                            color: palette.accent,
                            height: 9.h,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          strings.pct((progress * 100).round()),
                          style: AppTextStyles.fieldLabel(
                            context,
                          ).copyWith(fontSize: 12.sp, color: palette.accent),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    child: _ContinueButton(
                      label: buttonLabel,
                      onTap: allDone
                          ? onOpenCourses
                          : currentCourse == null
                          ? (state.loaded ? onAddCourse : null)
                          : () => onContinue(currentCourse.id),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(100.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(100.r),
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: 48.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                SolarIconsOutline.altArrowRight,
                size: 20.r,
                color: palette.accent,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.fieldLabel(
                    context,
                  ).copyWith(fontSize: 14.sp, color: palette.accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
