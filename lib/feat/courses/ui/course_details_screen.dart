import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/const/app_colors.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/course_catalog.dart';
import '../data/course_continue.dart';
import '../data/models/course_level.dart';
import '../data/models/course_lesson.dart';
import '../data/models/course_track.dart';
import '../data/repo/course_reminder_service.dart';
import '../logic/courses_cubit.dart';
import '../logic/courses_state.dart';
import 'course_navigation.dart';
import 'course_strings.dart';
import 'widgets/course_motion.dart';
import 'widgets/course_reminder_sheet.dart';
import 'widgets/watch_ring.dart';

class CourseDetailsScreen extends StatefulWidget {
  const CourseDetailsScreen({super.key, required this.courseId});

  final String courseId;

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  final Set<String> _expanded = {};
  bool _seeded = false;
  CourseReminderConfig? _reminder;

  @override
  void initState() {
    super.initState();
    _loadReminder();
  }

  Future<void> _loadReminder() async {
    final cfg = await CourseReminderService.instance.getForCourse(
      widget.courseId,
    );
    if (mounted) setState(() => _reminder = cfg);
  }

  Future<void> _openReminder(CourseTrack course) async {
    final updated = await showCourseReminderSheet(
      context,
      course: course,
      existing: _reminder,
    );
    if (updated != null && mounted) {
      setState(() => _reminder = updated);
    }
  }

  Future<void> _confirmDelete(CourseTrack course) async {
    if (course.isBuiltIn) return;
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final cubit = context.read<CoursesCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        title: Text(
          strings.deleteCourse,
          style: AppTextStyles.cardTitle(dialogContext),
        ),
        content: Text(
          strings.deleteCourseConfirm,
          style: AppTextStyles.caption(dialogContext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(strings.deleteCourse),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final deleted = await cubit.deleteCourse(course.id);
    if (deleted && mounted) {
      AppSnackBar.show(context, strings.courseDeleted);
      Navigator.of(context).pop();
    }
  }

  Future<void> _openLink(String link) async {
    final success = await launchUrl(
      Uri.parse(link),
      mode: LaunchMode.externalApplication,
    );
    if (!success && mounted) {
      AppSnackBar.show(context, CourseStrings.of(context).sourceUnavailable);
    }
  }

  void _toggle(String levelId) {
    setState(() {
      if (!_expanded.remove(levelId)) _expanded.add(levelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);

    final currentCourse = context.watch<CoursesCubit>().courseById(
      widget.courseId,
    );

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          strings.title,
          style: AppTextStyles.fieldLabel(context).copyWith(fontSize: 17.sp),
        ),
        actions: [
          if (currentCourse != null) ...[
            IconButton(
              onPressed: () => _openReminder(currentCourse),
              tooltip: strings.reminderSetTitle,
              icon: Icon(
                _reminder?.enabled == true
                    ? SolarIconsBold.bellBing
                    : SolarIconsOutline.bell,
                color: _reminder?.enabled == true
                    ? palette.accent
                    : palette.text,
              ),
            ),
            if (!currentCourse.isBuiltIn)
              IconButton(
                onPressed: () => _confirmDelete(currentCourse),
                tooltip: strings.deleteCourse,
                icon: Icon(
                  SolarIconsOutline.trashBinTrash,
                  color: AppColors.red,
                ),
              ),
          ],
        ],
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<CoursesCubit, CoursesState>(
          builder: (context, state) {
            final course = context.read<CoursesCubit>().courseById(
              widget.courseId,
            );
            if (course == null) {
              return Center(child: Text(strings.noLessons));
            }
            final current = currentLessonOf(course);
            if (!_seeded && course.levels.isNotEmpty) {
              _seeded = true;
              _expanded.add(current?.level.id ?? course.levels.first.id);
            }

            return AdaptiveContentWrapper(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
                    sliver: SliverToBoxAdapter(
                      child: Reveal(child: _CourseSummary(course: course)),
                    ),
                  ),
                  for (var index = 0; index < course.levels.length; index++)
                    ..._levelSlivers(
                      context,
                      course: course,
                      level: course.levels[index],
                      index: index,
                      locked: course.isLevelLocked(index),
                      loading: state.loading,
                      currentId: current?.lesson.id,
                    ),
                  SliverToBoxAdapter(child: SizedBox(height: 32.h)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _levelSlivers(
    BuildContext context, {
    required CourseTrack course,
    required CourseLevel level,
    required int index,
    required bool locked,
    required bool loading,
    required String? currentId,
  }) {
    final strings = CourseStrings.of(context);
    final open = _expanded.contains(level.id) && !locked;
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 10.h),
        sliver: SliverToBoxAdapter(
          child: Reveal(
            index: index + 1,
            child: _LevelHeader(
              level: level,
              locked: locked,
              open: open,
              onTap: locked ? null : () => _toggle(level.id),
            ),
          ),
        ),
      ),
      if (open && level.sourceUrl != null)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 10.h),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                _SourceButton(
                  icon: SolarIconsOutline.global,
                  label: strings.dwSource,
                  onTap: () => _openLink(level.sourceUrl!),
                ),
                if (course.id == 'german-government') ...[
                  SizedBox(height: 8.h),
                  _SourceButton(
                    icon: SolarIconsOutline.squareAcademicCap,
                    label: strings.vhsSource,
                    onTap: () => _openLink(CourseCatalog.vhsPortalUrl),
                  ),
                ],
              ],
            ),
          ),
        ),
      if (open && level.lessons.isEmpty)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 12.h),
          sliver: SliverToBoxAdapter(
            child: _EmptyLevel(
              loading: loading,
              onRetry: () => context.read<CoursesCubit>().refreshPlaylists(
                onlyMissing: true,
              ),
            ),
          ),
        ),
      if (open && level.lessons.isNotEmpty)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 8.h),
          sliver: SliverList.builder(
            itemCount: level.lessons.length,
            itemBuilder: (context, i) {
              final lesson = level.lessons[i];
              final tile = _LessonTile(
                number: i + 1,
                lesson: lesson,
                current: lesson.id == currentId,
                onTap: () => openLesson(
                  context,
                  courseId: course.id,
                  levelId: level.id,
                  lesson: lesson,
                ),
              );
              return i < 8 ? Reveal(index: i, dy: 12, child: tile) : tile;
            },
          ),
        ),
    ];
  }
}

class _CourseSummary extends StatelessWidget {
  const _CourseSummary({required this.course});

  final CourseTrack course;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final deep = Color.lerp(palette.accent, Colors.black, .38) ?? palette.accent;
    final percent = (course.progress * 100).round();

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26.r),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: isDark
              ? [palette.card, palette.card]
              : [palette.accent, deep],
        ),
        border: isDark ? Border.all(color: palette.border) : null,
        boxShadow: [
          BoxShadow(
            color: palette.accent.withValues(alpha: isDark ? .12 : .30),
            blurRadius: 24.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Row(
        children: [
          WatchRing(
            value: course.progress,
            size: 78,
            stroke: 8,
            color: isDark ? palette.accent : Colors.white,
            trackColor: isDark
                ? palette.accent.withValues(alpha: .14)
                : Colors.white.withValues(alpha: .25),
            child: Text(
              '$percent%',
              style: AppTextStyles.fieldLabel(context).copyWith(
                color: isDark ? palette.accent : Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.fieldLabel(context).copyWith(
                    color: isDark ? palette.text : Colors.white,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  strings.lessonsDone(
                    course.completedLessons,
                    course.totalLessons,
                  ),
                  style: AppTextStyles.caption(context).copyWith(
                    color: isDark
                        ? palette.textSecondary
                        : Colors.white.withValues(alpha: .85),
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${course.completedHours.toStringAsFixed(1)} ${strings.hoursDone} ${strings.hoursTotal} ${course.totalHours.toStringAsFixed(1)} ${strings.hours}',
                  style: AppTextStyles.caption(context).copyWith(
                    color: isDark
                        ? palette.textSecondary
                        : Colors.white.withValues(alpha: .85),
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelHeader extends StatelessWidget {
  const _LevelHeader({
    required this.level,
    required this.locked,
    required this.open,
    required this.onTap,
  });

  final CourseLevel level;
  final bool locked;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);

    return Pressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: open ? palette.accent.withValues(alpha: .45) : palette.border,
          ),
        ),
        child: Row(
          children: [
            WatchRing(
              value: locked ? 0 : level.progress,
              size: 46,
              stroke: 5,
              child: Icon(
                locked ? SolarIconsBold.lock : SolarIconsBold.playCircle,
                size: 18.r,
                color: locked ? palette.hint : palette.accent,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    level.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.fieldLabel(context).copyWith(
                      fontSize: 15.sp,
                      color: locked ? palette.textSecondary : palette.text,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    locked
                        ? strings.locked
                        : '${level.lessons.length} ${strings.lessons} · ${(level.progress * 100).round()}%',
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontSize: 12.sp),
                  ),
                ],
              ),
            ),
            if (!locked)
              AnimatedRotation(
                turns: open ? .5 : 0,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: Icon(
                  SolarIconsOutline.altArrowDown,
                  color: palette.textSecondary,
                  size: 22.r,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLevel extends StatelessWidget {
  const _EmptyLevel({required this.loading, required this.onRetry});

  final bool loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          if (loading)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: AppSkeleton(
                child: Column(
                  children: [
                    for (var i = 0; i < 2; i++)
                      Container(
                        height: 60.h,
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: palette.border),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(radius: 16),
                            SizedBox(width: 12),
                            Expanded(child: Text('Lesson title loading')),
                          ],
                        ),
                      ),
                  ],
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
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18.r),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.accent,
          side: BorderSide(color: palette.accent.withValues(alpha: .35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.number,
    required this.lesson,
    required this.current,
    required this.onTap,
  });

  final int number;
  final CourseLesson lesson;
  final bool current;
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
    final partial = !lesson.isCompleted && lesson.watchedSeconds > 0;

    final badgeColor = lesson.isLocked ? palette.hint : palette.accent;
    final Widget badgeChild = lesson.isCompleted
        ? Icon(SolarIconsBold.checkCircle, size: 20.r, color: Colors.white)
        : lesson.isLocked
        ? Icon(SolarIconsBold.lock, size: 16.r, color: Colors.white)
        : current
        ? Icon(SolarIconsBold.play, size: 16.r, color: Colors.white)
        : Text(
            '$number',
            style: AppTextStyles.fieldLabel(
              context,
            ).copyWith(color: palette.accent, fontSize: 13.sp),
          );
    final filledBadge = lesson.isCompleted || lesson.isLocked || current;

    final status = lesson.isLocked
        ? strings.locked
        : lesson.isCompleted
        ? '${strings.completed} · ${lesson.bestQuizPercent}%'
        : lesson.hasWatchedEnough
        ? strings.quizNeeded
        : partial
        ? '${(lesson.watchedFraction * 100).round()}%'
        : current
        ? strings.currentLesson
        : '${strings.lesson} $number';

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Pressable(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: current
                ? palette.accent.withValues(alpha: .08)
                : lesson.isCompleted
                ? palette.accent.withValues(alpha: .04)
                : palette.card,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: current
                  ? palette.accent.withValues(alpha: .55)
                  : palette.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filledBadge
                      ? badgeColor
                      : palette.accent.withValues(alpha: .10),
                ),
                child: badgeChild,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.fieldText(context).copyWith(
                        color: lesson.isLocked
                            ? palette.textSecondary
                            : palette.text,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    if (partial) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99.r),
                        child: LinearProgressIndicator(
                          value: lesson.watchedFraction,
                          minHeight: 4.h,
                          color: palette.accent,
                          backgroundColor: palette.accent.withValues(
                            alpha: .14,
                          ),
                        ),
                      ),
                      SizedBox(height: 5.h),
                    ],
                    Text(
                      status,
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(fontSize: 11.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                _duration(lesson.durationSeconds),
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
