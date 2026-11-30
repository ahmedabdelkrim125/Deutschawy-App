import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/course_model.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import 'home_card.dart';
import 'home_progress_bar.dart';
import 'home_ui.dart';

class HomeCourses extends StatelessWidget {
  const HomeCourses({super.key, required this.onAdd, required this.onOpen});

  final VoidCallback onAdd;
  final void Function(String courseId) onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final courses = state.data.courses;

        return HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.myCourses,
                      style: AppTextStyles.cardTitle(context),
                    ),
                  ),
                  HomePill(
                    label: strings.addCourse,
                    icon: Icons.add_rounded,
                    onTap: onAdd,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              if (courses.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  child: Text(
                    strings.noCourses,
                    style: AppTextStyles.caption(context).copyWith(height: 1.6),
                  ),
                )
              else
                for (final course in courses)
                  _CourseRow(course: course, onTap: () => onOpen(course.id)),
            ],
          ),
        );
      },
    );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow({required this.course, required this.onTap});

  final CourseModel course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final youtube = course.kind == CourseKind.youtube;
    final tint = youtube ? AppColors.red : AppColors.gold;

    return InkWell(
      borderRadius: BorderRadius.circular(16.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46.r,
              height: 46.r,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(
                youtube ? Icons.play_arrow_rounded : Icons.menu_book_rounded,
                size: 24.r,
                color: youtube ? Colors.white : AppColors.ink,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          course.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.fieldLabel(
                            context,
                          ).copyWith(fontSize: 15.sp),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        strings.pct(course.percent),
                        style: AppTextStyles.caption(
                          context,
                        ).copyWith(fontSize: 12.sp),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    strings.courseLine(
                      course.doneLectures,
                      course.totalLectures,
                      course.remainingHours,
                    ),
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontSize: 12.sp, color: palette.textSecondary),
                  ),
                  SizedBox(height: 8.h),
                  HomeProgressBar(value: course.progress),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
