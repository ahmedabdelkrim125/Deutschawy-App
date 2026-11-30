import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import 'home_card.dart';
import 'home_progress_bar.dart';
import 'home_ui.dart';

class HomeContinueCard extends StatelessWidget {
  const HomeContinueCard({
    super.key,
    required this.onContinue,
    required this.onAddCourse,
  });

  final void Function(String courseId) onContinue;
  final VoidCallback onAddCourse;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final data = state.data;
        final course = data.continueCourse;
        final hasCourses = data.courses.isNotEmpty;

        final title =
            course?.title ??
            (hasCourses ? strings.allCoursesDone : strings.noCourseTitle);

        return HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.continueFrom,
                style: AppTextStyles.caption(context).copyWith(
                  fontSize: 12.sp,
                  color: palette.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle(context),
              ),
              SizedBox(height: 4.h),
              if (course != null) ...[
                Text(
                  strings.nextLecture(
                    course.doneLectures + 1,
                    course.lectureMinutes,
                  ),
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 13.sp),
                ),
                SizedBox(height: 12.h),
                HomeProgressBar(value: course.progress, flag: true),
                SizedBox(height: 8.h),
                Text(
                  strings.progressLine(course.percent, course.remainingHours),
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 12.sp),
                ),
              ] else
                Text(
                  hasCourses ? strings.planAllDone : strings.noCourseSub,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 13.sp, height: 1.6),
                ),
              SizedBox(height: 12.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: HomeButton(
                      label: course != null
                          ? strings.continueLecture
                          : strings.addCourse,
                      icon: course != null
                          ? Icons.play_arrow_rounded
                          : Icons.add_rounded,
                      onTap: course != null
                          ? () => onContinue(course.id)
                          : onAddCourse,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Image.asset(
                    AppImages.homeMascot,
                    width: 96.r,
                    height: 80.r,
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
