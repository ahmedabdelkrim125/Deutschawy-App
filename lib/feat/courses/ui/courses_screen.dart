import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_colors.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../data/models/course_track.dart';
import '../logic/courses_cubit.dart';
import '../logic/courses_state.dart';
import 'course_strings.dart';
import 'course_details_screen.dart';
import 'widgets/add_course_sheet.dart';
import 'widgets/course_progress_bar.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _CoursesView();
  }
}

class _CoursesView extends StatelessWidget {
  const _CoursesView();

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

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: AdaptiveContentWrapper(
          child: BlocBuilder<CoursesCubit, CoursesState>(
            builder: (context, state) {
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: _CoursesHeader(
                        onAdd: () => _addCourse(context),
                        onRefresh: () =>
                            context.read<CoursesCubit>().refreshPlaylists(),
                      ),
                    ),
                  ),
                  if (state.loading)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 0),
                      sliver: SliverToBoxAdapter(
                        child: LinearProgressIndicator(
                          color: palette.accent,
                          backgroundColor: palette.accent.withValues(
                            alpha: .12,
                          ),
                          minHeight: 3,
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
                  if (state.courses.isEmpty && !state.loaded)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 0),
                      sliver: SliverToBoxAdapter(
                        child: Skeletonizer(
                          effect: SolidColorEffect(color: palette.border),
                          child: Column(
                            children: const [
                              _CourseSkeletonCard(),
                              _CourseSkeletonCard(),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 130.h),
                      sliver: SliverList.separated(
                        itemCount: state.courses.length,
                        separatorBuilder: (_, _) => SizedBox(height: 14.h),
                        itemBuilder: (context, index) {
                          final course = state.courses[index];
                          return TweenAnimationBuilder<double>(
                            key: ValueKey(course.id),
                            tween: Tween(begin: 0, end: 1),
                            duration: Duration(
                              milliseconds:
                                  280 + index.clamp(0, 6).toInt() * 35,
                            ),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) => Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, (1 - value) * 14.h),
                                child: child,
                              ),
                            ),
                            child: _CourseCard(
                              course: course,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<CoursesCubit>(),
                                    child: CourseDetailsScreen(
                                      courseId: course.id,
                                    ),
                                  ),
                                ),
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
  const _CoursesHeader({required this.onAdd, required this.onRefresh});

  final VoidCallback onAdd;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final strings = CourseStrings.of(context);
    final palette = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.title, style: AppTextStyles.cardTitle(context)),
                  SizedBox(height: 5.h),
                  Text(strings.subtitle, style: AppTextStyles.caption(context)),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: onRefresh,
              tooltip: strings.refresh,
              icon: const Icon(SolarIconsOutline.refresh),
              style: IconButton.styleFrom(
                foregroundColor: palette.accent,
                backgroundColor: palette.accent.withValues(alpha: .10),
              ),
            ),
          ],
        ),
        SizedBox(height: 18.h),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(SolarIconsBold.addCircle),
            label: Text(
              strings.addCourse,
              style: AppTextStyles.fieldLabel(
                context,
              ).copyWith(color: Colors.white),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.onTap});

  final CourseTrack course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final hours = course.totalHours;
    final awaitingPlaylist =
        course.totalLessons == 0 &&
        course.levels.any((level) => level.playlistUrl != null);
    final hoursText = awaitingPlaylist
        ? strings.loading
        : '${hours.toStringAsFixed(hours < 10 ? 1 : 0)} ${strings.hours}';

    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(22.r),
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: .06),
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(17.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: BoxDecoration(
                      color: AppColors.redPale,
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: Icon(
                      course.isBuiltIn
                          ? SolarIconsOutline.bookBookmark
                          : SolarIconsOutline.videoLibrary,
                      color: palette.accent,
                      size: 25.r,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.fieldLabel(context).copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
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
                  Icon(
                    strings.code == 'ar'
                        ? SolarIconsOutline.altArrowLeft
                        : SolarIconsOutline.altArrowRight,
                    color: palette.hint,
                    size: 24.r,
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  _InfoChip(
                    icon: SolarIconsOutline.layers,
                    label: '${course.levels.length} ${strings.level}',
                  ),
                  SizedBox(width: 8.w),
                  _InfoChip(
                    icon: SolarIconsOutline.playCircle,
                    label: '${course.totalLessons} ${strings.lessons}',
                  ),
                  const Spacer(),
                  Text(
                    hoursText,
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  Expanded(child: CourseProgressBar(value: course.progress)),
                  SizedBox(width: 10.w),
                  Text(
                    '${(course.progress * 100).round()}%',
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(color: palette.accent, fontSize: 12.sp),
                  ),
                ],
              ),
            ],
          ),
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
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: .65),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.r, color: palette.textSecondary),
          SizedBox(width: 5.w),
          Text(
            label,
            style: AppTextStyles.caption(context).copyWith(fontSize: 11.sp),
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
      height: 170.h,
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(17.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Deutsch mit Hend'),
          Spacer(),
          Text('5 levels   ·   120 lessons'),
          SizedBox(height: 12),
          LinearProgressIndicator(value: .4),
        ],
      ),
    );
  }
}
