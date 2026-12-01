import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../data/course_catalog.dart';
import '../data/models/course_level.dart';
import '../data/models/course_lesson.dart';
import '../data/models/course_track.dart';
import '../logic/courses_cubit.dart';
import '../logic/courses_state.dart';
import 'course_strings.dart';
import 'widgets/course_progress_bar.dart';
import 'youtube_video_screen.dart';

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({super.key, required this.courseId});

  final String courseId;

  Future<void> _openLink(BuildContext context, String link) async {
    final success = await launchUrl(
      Uri.parse(link),
      mode: LaunchMode.externalApplication,
    );
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(CourseStrings.of(context).sourceUnavailable)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          strings.title,
          style: AppTextStyles.fieldLabel(context).copyWith(fontSize: 17.sp),
        ),
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<CoursesCubit, CoursesState>(
          builder: (context, state) {
            final course = context.read<CoursesCubit>().courseById(courseId);
            if (course == null) {
              return Center(child: Text(strings.noLessons));
            }
            return AdaptiveContentWrapper(
              child: ListView(
                padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 32.h),
                children: [
                  _CourseSummary(course: course),
                  SizedBox(height: 18.h),
                  for (var index = 0; index < course.levels.length; index++)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: _LevelCard(
                        course: course,
                        level: course.levels[index],
                        locked: course.isLevelLocked(index),
                        loading: state.loading,
                        onRetry: () => context
                            .read<CoursesCubit>()
                            .refreshPlaylists(onlyMissing: true),
                        onOpenLesson: (lesson) => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider.value(
                              value: context.read<CoursesCubit>(),
                              child: YoutubeVideoScreen(
                                courseId: course.id,
                                levelId: course.levels[index].id,
                                lesson: lesson,
                              ),
                            ),
                          ),
                        ),
                        onOpenSource: course.levels[index].sourceUrl == null
                            ? null
                            : () => _openLink(
                                context,
                                course.levels[index].sourceUrl!,
                              ),
                        onOpenVhs: course.id == 'german-government'
                            ? () =>
                                  _openLink(context, CourseCatalog.vhsPortalUrl)
                            : null,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CourseSummary extends StatelessWidget {
  const _CourseSummary({required this.course});

  final CourseTrack course;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final doneHours = course.completedHours;
    final totalHours = course.totalHours;

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 16.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(course.title, style: AppTextStyles.cardTitle(context)),
          SizedBox(height: 5.h),
          Text(course.subtitle, style: AppTextStyles.caption(context)),
          SizedBox(height: 18.h),
          CourseProgressBar(value: course.progress),
          SizedBox(height: 9.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${strings.progress} · ${(course.progress * 100).round()}%',
                  style: AppTextStyles.fieldLabel(
                    context,
                  ).copyWith(color: palette.accent, fontSize: 13.sp),
                ),
              ),
              Text(
                '${doneHours.toStringAsFixed(1)} ${strings.hoursDone} ${strings.hoursTotal} ${totalHours.toStringAsFixed(1)} ${strings.hours}',
                style: AppTextStyles.caption(context).copyWith(fontSize: 11.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.course,
    required this.level,
    required this.locked,
    required this.loading,
    required this.onRetry,
    required this.onOpenLesson,
    required this.onOpenSource,
    required this.onOpenVhs,
  });

  final CourseTrack course;
  final CourseLevel level;
  final bool locked;
  final bool loading;
  final VoidCallback onRetry;
  final ValueChanged<CourseLesson> onOpenLesson;
  final VoidCallback? onOpenSource;
  final VoidCallback? onOpenVhs;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .035),
            blurRadius: 12.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          enabled: !locked,
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 3.h),
          childrenPadding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
          iconColor: palette.accent,
          collapsedIconColor: palette.textSecondary,
          trailing: locked
              ? Icon(SolarIconsBold.lock, color: palette.hint, size: 20.r)
              : null,
          title: Text(
            level.title,
            style: AppTextStyles.fieldLabel(context).copyWith(
              fontSize: 15.sp,
              color: locked ? palette.textSecondary : palette.text,
            ),
          ),
          subtitle: Text(
            locked
                ? strings.locked
                : '${level.lessons.length} ${strings.lessons} · ${(level.progress * 100).round()}%',
            style: AppTextStyles.caption(context).copyWith(fontSize: 12.sp),
          ),
          children: [
            if (!locked && level.sourceUrl != null) ...[
              _SourceButton(
                icon: SolarIconsOutline.global,
                label: strings.dwSource,
                onTap: onOpenSource!,
              ),
              SizedBox(height: 8.h),
              _SourceButton(
                icon: SolarIconsOutline.squareAcademicCap,
                label: strings.vhsSource,
                onTap: onOpenVhs!,
              ),
              SizedBox(height: 10.h),
            ],
            if (level.lessons.isEmpty)
              Padding(
                padding: EdgeInsets.all(12.r),
                child: Column(
                  children: [
                    if (loading)
                      Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: LinearProgressIndicator(
                          color: palette.accent,
                          backgroundColor: palette.accent.withValues(
                            alpha: .12,
                          ),
                        ),
                      ),
                    Text(
                      loading ? strings.loading : strings.noLessons,
                      style: AppTextStyles.caption(context),
                      textAlign: TextAlign.center,
                    ),
                    if (!loading) ...[
                      SizedBox(height: 8.h),
                      TextButton.icon(
                        onPressed: onRetry,
                        icon: const Icon(SolarIconsOutline.refresh),
                        label: Text(strings.refresh),
                      ),
                    ],
                  ],
                ),
              )
            else
              for (var index = 0; index < level.lessons.length; index++)
                _LessonTile(
                  number: index + 1,
                  lesson: level.lessons[index],
                  onTap: () => onOpenLesson(level.lessons[index]),
                ),
          ],
        ),
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18.r),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.accent,
        side: BorderSide(color: palette.accent.withValues(alpha: .35)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13.r),
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.number,
    required this.lesson,
    required this.onTap,
  });

  final int number;
  final CourseLesson lesson;
  final VoidCallback onTap;

  String _duration(int seconds) {
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final remainderSeconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainderSeconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${remainderSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final enabled = !lesson.isLocked;
    final icon = lesson.isCompleted
        ? SolarIconsBold.checkCircle
        : lesson.isLocked
        ? SolarIconsBold.lock
        : SolarIconsBold.playCircle;

    return Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: Material(
        color: lesson.isCompleted
            ? palette.accent.withValues(alpha: .055)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(13.r),
        child: ListTile(
          enabled: enabled,
          onTap: enabled ? onTap : null,
          dense: true,
          leading: Icon(
            icon,
            color: lesson.isLocked ? palette.hint : palette.accent,
            size: 22.r,
          ),
          title: Text(
            lesson.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.fieldText(context).copyWith(
              color: lesson.isLocked ? palette.textSecondary : palette.text,
              fontSize: 13.sp,
            ),
          ),
          subtitle: Text(
            lesson.isLocked
                ? strings.locked
                : lesson.isCompleted
                ? strings.completed
                : lesson.hasWatchedEnough
                ? strings.quizNeeded
                : '${strings.lesson} $number',
            style: AppTextStyles.caption(context).copyWith(fontSize: 11.sp),
          ),
          trailing: Text(
            _duration(lesson.durationSeconds),
            style: AppTextStyles.caption(context).copyWith(fontSize: 11.sp),
          ),
        ),
      ),
    );
  }
}
