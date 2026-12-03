import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../courses/data/models/course_track.dart';
import '../../courses/logic/courses_cubit.dart';
import '../../courses/ui/course_details_screen.dart';
import '../../courses/ui/widgets/add_course_sheet.dart' as courses;
import '../../notifications/ui/notifications_screen.dart';
import '../../vocabulary/logic/vocab_cubit.dart';
import '../logic/home_cubit.dart';
import '../logic/home_state.dart';
import 'sheets/badges_sheet.dart';
import 'sheets/streak_quest_sheet.dart';
import 'widgets/home_badge_card.dart';
import 'widgets/home_continue_card.dart';
import 'widgets/home_goal_card.dart';
import 'widgets/home_header.dart';
import 'widgets/home_quick_hub.dart';
import 'widgets/home_stats_row.dart';
import 'widgets/home_ui.dart';
import 'widgets/home_week_chart.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCourses,
    required this.onOpenWords,
  });

  final VoidCallback onOpenCourses;
  final VoidCallback onOpenWords;

  @override
  Widget build(BuildContext context) {
    return _HomeView(onOpenCourses: onOpenCourses, onOpenWords: onOpenWords);
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView({required this.onOpenCourses, required this.onOpenWords});

  final VoidCallback onOpenCourses;
  final VoidCallback onOpenWords;

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  Future<void> _addCourse() async {
    final cubit = context.read<CoursesCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const courses.AddCourseSheet(),
      ),
    );
  }

  void _openCourse(String id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<CoursesCubit>(),
          child: CourseDetailsScreen(courseId: id),
        ),
      ),
    );
  }

  CourseTrack? _nextCourse() {
    final courses = context.read<CoursesCubit>().state.courses;
    for (final course in courses) {
      if (course.hasProgress && course.completedLessons < course.totalLessons) {
        return course;
      }
    }
    for (final course in courses) {
      if (course.totalLessons == 0 ||
          course.completedLessons < course.totalLessons) {
        return course;
      }
    }
    return null;
  }

  Future<void> _startSession() async {
    final coursesState = context.read<CoursesCubit>().state;
    if (!coursesState.loaded) {
      widget.onOpenCourses();
      return;
    }
    final course = _nextCourse();
    if (course == null) {
      if (coursesState.courses.isEmpty) {
        await _addCourse();
      } else {
        widget.onOpenCourses();
      }
    } else {
      _openCourse(course.id);
    }
  }

  void _openBadges() =>
      showHomeSheet<void>(context, builder: (_) => const BadgesSheet());

  void _openNotifications() {
    final vocabCubit = context.read<VocabCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: vocabCubit,
          child: NotificationsScreen(onOpenWords: widget.onOpenWords),
        ),
      ),
    );
  }

  void _openWeek() =>
      showHomeSheet<void>(context, builder: (_) => const HomeWeekChart());

  void _openStreakQuest() => showHomeSheet<void>(
    context,
    builder: (_) => StreakQuestSheet(onStartSession: _startSession),
  );

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (a, b) => b.celebrate != null && a.celebrate != b.celebrate,
      listener: (context, state) {
        homeToast(context, strings.badgeUnlocked(state.celebrate!));
        context.read<HomeCubit>().clearCelebrate();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: AdaptiveContentWrapper(
            child: BlocBuilder<HomeCubit, HomeState>(
              buildWhen: (a, b) => a.loaded != b.loaded,
              builder: (context, state) {
                if (!state.loaded) {
                  return const _HomeLoadingSkeleton();
                }
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      FadeSlideIn(
                        child: HomeHeader(
                          onNotificationsTap: _openNotifications,
                        ),
                      ),
                      FadeSlideIn(
                        index: 1,
                        child: HomeGoalCard(onStartSession: _startSession),
                      ),
                      FadeSlideIn(
                        index: 2,
                        child: HomeStatsRow(
                          onStreakTap: _openStreakQuest,
                          onWordsTap: widget.onOpenWords,
                          onHoursTap: _openWeek,
                        ),
                      ),
                      FadeSlideIn(
                        index: 3,
                        child: HomeQuickHub(
                          onOpenWords: widget.onOpenWords,
                          onOpenWeek: _openWeek,
                        ),
                      ),
                      FadeSlideIn(
                        index: 4,
                        child: HomeContinueCard(
                          onContinue: _openCourse,
                          onAddCourse: _addCourse,
                          onOpenCourses: widget.onOpenCourses,
                        ),
                      ),
                      FadeSlideIn(
                        index: 5,
                        child: HomeBadgeCard(onAll: _openBadges),
                      ),
                      SizedBox(height: 120.h),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeLoadingSkeleton extends StatelessWidget {
  const _HomeLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    Widget card({required double height, EdgeInsetsGeometry? margin}) {
      return Container(
        height: height,
        width: double.infinity,
        margin: margin ?? EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Deutschawy Title Placeholder'),
            SizedBox(height: 10.h),
            const Text('Secondary progress summary text'),
          ],
        ),
      );
    }

    return AppSkeleton(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 16.h),
              child: const Row(
                children: [
                  CircleAvatar(radius: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome back learner'),
                        SizedBox(height: 6),
                        Text('Ready to continue?'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            card(height: 150.h),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) SizedBox(width: 10.w),
                    Expanded(
                      child: Container(
                        height: 98.h,
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(22.r),
                          border: Border.all(color: palette.border),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            card(height: 112.h),
            card(height: 132.h),
          ],
        ),
      ),
    );
  }
}
