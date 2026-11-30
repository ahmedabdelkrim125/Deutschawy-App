import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import '../widgets/home_progress_bar.dart';
import '../widgets/home_ui.dart';
import 'lecture_sheet.dart';

class CourseSheet extends StatelessWidget {
  const CourseSheet({super.key, required this.courseId});

  final String courseId;

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final strings = context.strings;
    final palette = context.colors;
    final cubit = context.read<HomeCubit>();
    final navigator = Navigator.of(context);

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        content: Text(
          strings.deleteConfirm,
          style: AppTextStyles.fieldText(dialogContext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              strings.cancel,
              style: AppTextStyles.link(
                dialogContext,
              ).copyWith(color: palette.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              strings.delete,
              style: AppTextStyles.link(
                dialogContext,
              ).copyWith(color: palette.error),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await cubit.deleteCourse(id);
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final matches = state.data.courses.where((c) => c.id == courseId);
        if (matches.isEmpty) return const SizedBox.shrink();
        final course = matches.first;
        final cubit = context.read<HomeCubit>();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(course.title, style: AppTextStyles.cardTitle(context)),
            SizedBox(height: 6.h),
            Text(
              strings.courseLine(
                course.doneLectures,
                course.totalLectures,
                course.remainingHours,
              ),
              style: AppTextStyles.caption(context),
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(child: HomeProgressBar(value: course.progress)),
                SizedBox(width: 10.w),
                Text(
                  strings.pct(course.percent),
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
            SizedBox(height: 22.h),
            HomeButton(
              label: course.isFinished
                  ? strings.courseFinished
                  : strings.markLecture,
              icon: Icons.check_rounded,
              onTap: course.isFinished
                  ? null
                  : () {
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      showHomeSheet<void>(
                        navigator.context,
                        cubit: cubit,
                        builder: (_) => LectureSheet(courseId: course.id),
                      );
                    },
            ),
            SizedBox(height: 10.h),
            HomeButton(
              label: strings.undoLecture,
              icon: Icons.undo_rounded,
              filled: false,
              onTap: course.doneLectures == 0
                  ? null
                  : () => cubit.adjustLectures(course.id, -1),
            ),
            SizedBox(height: 10.h),
            HomeButton(
              label: strings.deleteCourse,
              icon: Icons.delete_outline_rounded,
              filled: false,
              danger: true,
              onTap: () => _confirmDelete(context, course.id),
            ),
          ],
        );
      },
    );
  }
}
