import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_colors.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/course_continue.dart';
import '../data/models/course_track.dart';
import '../data/repo/course_reminder_service.dart';
import '../logic/courses_cubit.dart';
import '../logic/courses_state.dart';
import 'course_details_screen.dart';
import 'course_navigation.dart';
import 'course_strings.dart';
import 'widgets/add_course_sheet.dart';
import 'widgets/course_reminder_sheet.dart';
import 'widgets/coverage_bar.dart';
import 'widgets/course_motion.dart';
import 'widgets/watch_ring.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  Map<String, CourseReminderConfig> _reminders = {};

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final all = await CourseReminderService.instance.loadAll();
    if (mounted) setState(() => _reminders = all);
  }

  @override
  Widget build(BuildContext context) {
    return _CoursesView(
      reminders: _reminders,
      onRemindersChanged: _loadReminders,
    );
  }
}

class _CoursesView extends StatelessWidget {
  const _CoursesView({
    required this.reminders,
    required this.onRemindersChanged,
  });

  final Map<String, CourseReminderConfig> reminders;
  final VoidCallback onRemindersChanged;

  Future<void> _addCourse(BuildContext context) async {
    final cubit = context.read<CoursesCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const AddCourseSheet()),
    );
  }

  Future<void> _openReminder(BuildContext context, CourseTrack course) async {
    final updated = await showCourseReminderSheet(
      context,
      course: course,
      existing: reminders[course.id],
    );
    if (updated != null) {
      onRemindersChanged();
    }
  }

  Future<void> _confirmDelete(BuildContext context, CourseTrack course) async {
    if (course.isBuiltIn) return;
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final cubit = context.read<CoursesCubit>();

    final confirmed = await showDialog<bool>(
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
    if (confirmed != true || !context.mounted) return;
    final deleted = await cubit.deleteCourse(course.id);
    if (deleted && context.mounted) {
      onRemindersChanged();
      AppSnackBar.show(context, strings.courseDeleted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: AdaptiveContentWrapper(
          child: BlocBuilder<CoursesCubit, CoursesState>(
            builder: (context, state) {
              final target = findContinueTarget(state.courses);
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: Reveal(
                        child: _CoursesHeader(
                          loading: state.loading,
                          onRefresh: () =>
                              context.read<CoursesCubit>().refreshPlaylists(),
                        ),
                      ),
                    ),
                  ),
                  if (state.loading && state.courses.isNotEmpty)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 0),
                      sliver: SliverToBoxAdapter(
                        child: AppSkeleton(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              color: palette.card,
                              borderRadius: BorderRadius.circular(18.r),
                              border: Border.all(color: palette.border),
                            ),
                            child: Text(strings.loading),
                          ),
                        ),
                      ),
                    ),
                  if (state.error != null)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 0),
                      sliver: SliverToBoxAdapter(
                        child: _ErrorCard(
                          message: state.error!,
                          onRetry: () =>
                              context.read<CoursesCubit>().refreshPlaylists(),
                        ),
                      ),
                    ),
                  if (target != null)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 0),
                      sliver: SliverToBoxAdapter(
                        child: Reveal(
                          index: 1,
                          child: _ContinueHero(target: target),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: Reveal(
                        index: 2,
                        child: _AddCourseButton(
                          onTap: () => _addCourse(context),
                        ),
                      ),
                    ),
                  ),
                  if (state.courses.isEmpty && !state.loaded)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 0),
                      sliver: SliverToBoxAdapter(
                        child: Skeletonizer(
                          effect: SolidColorEffect(color: palette.border),
                          child: const Column(
                            children: [
                              _CourseSkeletonCard(),
                              _CourseSkeletonCard(),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 130.h),
                      sliver: SliverList.separated(
                        itemCount: state.courses.length,
                        separatorBuilder: (_, _) => SizedBox(height: 14.h),
                        itemBuilder: (context, index) {
                          final course = state.courses[index];
                          return Reveal(
                            key: ValueKey(course.id),
                            index: index + 3,
                            child: RepaintBoundary(
                              child: _CourseCard(
                                course: course,
                                reminder: reminders[course.id],
                                onTap: () async {
                                  await Navigator.of(context).push(
                                    courseRoute<void>(
                                      BlocProvider.value(
                                        value: context.read<CoursesCubit>(),
                                        child: CourseDetailsScreen(
                                          courseId: course.id,
                                        ),
                                      ),
                                    ),
                                  );
                                  onRemindersChanged();
                                },
                                onReminder: () => _openReminder(context, course),
                                onDelete: course.isBuiltIn
                                    ? null
                                    : () => _confirmDelete(context, course),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CoursesHeader extends StatelessWidget {
  const _CoursesHeader({required this.loading, required this.onRefresh});

  final bool loading;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final strings = CourseStrings.of(context);
    final palette = context.colors;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.title,
                style: AppTextStyles.onboardingTitle(
                  context,
                ).copyWith(fontSize: 28.sp, height: 1.25),
              ),
              SizedBox(height: 4.h),
              Text(strings.subtitle, style: AppTextStyles.caption(context)),
            ],
          ),
        ),
        _SpinningButton(spinning: loading, onTap: onRefresh, tooltip: strings.refresh, color: palette.accent),
      ],
    );
  }
}

class _SpinningButton extends StatefulWidget {
  const _SpinningButton({
    required this.spinning,
    required this.onTap,
    required this.tooltip,
    required this.color,
  });

  final bool spinning;
  final VoidCallback onTap;
  final String tooltip;
  final Color color;

  @override
  State<_SpinningButton> createState() => _SpinningButtonState();
}

class _SpinningButtonState extends State<_SpinningButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.spinning) _controller.repeat();
  }

  @override
  void didUpdateWidget(_SpinningButton old) {
    super.didUpdateWidget(old);
    if (widget.spinning && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.spinning && _controller.isAnimating) {
      _controller.animateTo(1).whenComplete(() {
        if (mounted) _controller.value = 0;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: Pressable(
        onTap: widget.onTap,
        child: Container(
          width: 46.r,
          height: 46.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: .10),
          ),
          child: RotationTransition(
            turns: _controller,
            child: Icon(
              SolarIconsOutline.refresh,
              color: widget.color,
              size: 22.r,
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueHero extends StatelessWidget {
  const _ContinueHero({required this.target});

  final LessonRef target;

  String _time(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final lesson = target.lesson;
    final started = lesson.watchedSeconds > 0;
    final deep = Color.lerp(palette.accent, Colors.black, .38) ?? palette.accent;
    final coverage = lesson.coverage;

    return Pressable(
      onTap: () => openLesson(
        context,
        courseId: target.course.id,
        levelId: target.level.id,
        lesson: lesson,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28.r),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [palette.accent, deep],
          ),
          boxShadow: [
            BoxShadow(
              color: palette.accent.withValues(alpha: .34),
              blurRadius: 28.r,
              offset: Offset(0, 12.h),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28.r),
          child: Stack(
            children: [
              PositionedDirectional(
                top: -36.r,
                end: -24.r,
                child: Container(
                  width: 130.r,
                  height: 130.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .08),
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: -46.r,
                start: -30.r,
                child: Container(
                  width: 120.r,
                  height: 120.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .06),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _Thumb(videoId: lesson.videoId),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                started
                                    ? strings.lessonPlayerSubtitle
                                    : strings.startWatching,
                                style: AppTextStyles.caption(context).copyWith(
                                  color: Colors.white.withValues(alpha: .78),
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                lesson.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.fieldLabel(context)
                                    .copyWith(
                                      color: Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w800,
                                      height: 1.35,
                                    ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                target.course.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption(context).copyWith(
                                  color: Colors.white.withValues(alpha: .78),
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    CoverageBar(
                      coverage: coverage,
                      duration: lesson.durationSeconds,
                      revision: lesson.watchedSeconds,
                      height: 7,
                      color: Colors.white,
                      trackColor: Colors.white.withValues(alpha: .24),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            started && lesson.resumeSeconds > 0
                                ? '${strings.resumeLabel} ${_time(lesson.resumeSeconds)}'
                                : '${(lesson.watchedFraction * 100).round()}%',
                            style: AppTextStyles.fieldLabel(context).copyWith(
                              color: Colors.white,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                SolarIconsBold.play,
                                size: 16.r,
                                color: deep,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                strings.continueWatching,
                                style: AppTextStyles.fieldLabel(context)
                                    .copyWith(color: deep, fontSize: 13.sp),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.videoId});

  final String videoId;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: SizedBox(
        width: 112.w,
        height: 76.h,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: Colors.black.withValues(alpha: .25)),
            Image.network(
              'https://img.youtube.com/vi/$videoId/mqdefault.jpg',
              fit: BoxFit.cover,
              gaplessPlayback: true,
              frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 300),
                child: child,
              ),
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            Center(
              child: Container(
                width: 34.r,
                height: 34.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: .45),
                ),
                child: Icon(
                  SolarIconsBold.play,
                  color: Colors.white,
                  size: 16.r,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCourseButton extends StatelessWidget {
  const _AddCourseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);

    return Pressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: palette.accent.withValues(alpha: .28)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(SolarIconsBold.addCircle, color: palette.accent, size: 22.r),
            SizedBox(width: 8.w),
            Text(
              strings.addCourse,
              style: AppTextStyles.fieldLabel(
                context,
              ).copyWith(color: palette.accent, fontSize: 14.sp),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.onTap,
    required this.onReminder,
    this.reminder,
    this.onDelete,
  });

  final CourseTrack course;
  final CourseReminderConfig? reminder;
  final VoidCallback onTap;
  final VoidCallback onReminder;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hours = course.totalHours;
    final awaitingPlaylist =
        course.totalLessons == 0 &&
        course.levels.any((level) => level.playlistUrl != null);
    final hoursText = awaitingPlaylist
        ? strings.loading
        : '${hours.toStringAsFixed(hours < 10 ? 1 : 0)} ${strings.hours}';
    final percent = (course.progress * 100).round();
    final reminderActive = reminder?.enabled == true;
    final reminderTime = reminderActive
        ? MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay(hour: reminder!.hour, minute: reminder!.minute),
          )
        : null;

    return Pressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(26.r),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: palette.text.withValues(alpha: isDark ? .18 : .05),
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
                WatchRing(
                  value: course.progress,
                  size: 62,
                  stroke: 6,
                  child: Text(
                    '$percent%',
                    style: AppTextStyles.fieldLabel(context).copyWith(
                      color: palette.accent,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.fieldLabel(context).copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        course.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption(
                          context,
                        ).copyWith(fontSize: 12.sp),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onReminder,
                  tooltip: strings.reminderSetTitle,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    reminderActive
                        ? SolarIconsBold.bellBing
                        : SolarIconsOutline.bell,
                    color: reminderActive ? palette.accent : palette.textSecondary,
                    size: 20.r,
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    tooltip: strings.deleteCourse,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      SolarIconsOutline.trashBinTrash,
                      color: palette.error,
                      size: 20.r,
                    ),
                  ),
              ],
            ),
            SizedBox(height: 14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _InfoChip(
                  icon: SolarIconsOutline.layers,
                  label: '${course.levels.length} ${strings.level}',
                ),
                _InfoChip(
                  icon: SolarIconsOutline.playCircle,
                  label:
                      '${course.completedLessons}/${course.totalLessons} ${strings.lessons}',
                ),
                _InfoChip(
                  icon: SolarIconsOutline.squareAcademicCap,
                  label: hoursText,
                ),
                if (reminderActive && reminderTime != null)
                  _InfoChip(
                    icon: SolarIconsBold.bell,
                    label: '${strings.reminderActive} · $reminderTime',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.r, color: palette.accent),
          SizedBox(width: 5.w),
          Text(
            label,
            style: AppTextStyles.caption(
              context,
            ).copyWith(fontSize: 11.sp, color: palette.text),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.error.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.error.withValues(alpha: .20)),
      ),
      child: Row(
        children: [
          Icon(SolarIconsBold.dangerCircle, color: palette.error),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              '${CourseStrings.of(context).error}\n$message',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(
                context,
              ).copyWith(color: palette.error),
            ),
          ),
          IconButton(
            onPressed: onRetry,
            tooltip: CourseStrings.of(context).refresh,
            icon: Icon(SolarIconsOutline.refresh, color: palette.error),
          ),
        ],
      ),
    );
  }
}

class _CourseSkeletonCard extends StatelessWidget {
  const _CourseSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      height: 150.h,
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(17.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: palette.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Deutsch mit Hend'),
          Spacer(),
          Text('5 levels   ·   120 lessons'),
          SizedBox(height: 12),
          Bone.text(width: 220),
        ],
      ),
    );
  }
}
