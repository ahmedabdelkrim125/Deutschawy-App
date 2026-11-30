import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import '../widgets/home_ui.dart';

class LectureSheet extends StatefulWidget {
  const LectureSheet({super.key, required this.courseId});

  final String courseId;

  @override
  State<LectureSheet> createState() => _LectureSheetState();
}

class _LectureSheetState extends State<LectureSheet> {
  static const List<int> _options = [10, 15, 25, 30, 45, 60];

  int? _minutes;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final matches = state.data.courses.where(
          (c) => c.id == widget.courseId,
        );
        if (matches.isEmpty) return const SizedBox.shrink();
        final course = matches.first;
        final minutes = _minutes ?? course.lectureMinutes;
        final options = {..._options, course.lectureMinutes}.toList()..sort();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.lectureTitle(course.doneLectures + 1),
              style: AppTextStyles.cardTitle(context),
            ),
            SizedBox(height: 4.h),
            Text(course.title, style: AppTextStyles.caption(context)),
            SizedBox(height: 20.h),
            Text(
              strings.studyMinutes,
              style: AppTextStyles.fieldLabel(context),
            ),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final option in options)
                  ChoiceChip(
                    label: Text(strings.minutesUnit(option)),
                    selected: option == minutes,
                    onSelected: (_) => setState(() => _minutes = option),
                    showCheckmark: false,
                    backgroundColor: palette.fieldFill,
                    selectedColor: palette.primary,
                    side: BorderSide(color: palette.border),
                    labelStyle: AppTextStyles.fieldLabel(context).copyWith(
                      color: option == minutes
                          ? palette.onPrimary
                          : palette.text,
                    ),
                  ),
              ],
            ),
            SizedBox(height: 22.h),
            HomeButton(
              label: strings.finishLecture,
              icon: Icons.check_rounded,
              onTap: () async {
                final cubit = context.read<HomeCubit>();
                final navigator = Navigator.of(context);
                final rootContext = navigator.context;
                await cubit.completeLecture(course.id, minutes);
                navigator.pop();
                if (rootContext.mounted) {
                  homeToast(rootContext, strings.lectureSaved);
                }
              },
            ),
          ],
        );
      },
    );
  }
}
