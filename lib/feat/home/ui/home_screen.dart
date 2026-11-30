import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/localization/home_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../data/repo/home_repo.dart';
import '../logic/home_cubit.dart';
import '../logic/home_state.dart';
import 'sheets/add_course_sheet.dart';
import 'sheets/badges_sheet.dart';
import 'sheets/course_sheet.dart';
import 'sheets/lecture_sheet.dart';
import 'sheets/quiz_sheet.dart';
import 'widgets/home_badge_card.dart';
import 'widgets/home_continue_card.dart';
import 'widgets/home_courses.dart';
import 'widgets/home_daily_plan.dart';
import 'widgets/home_header.dart';
import 'widgets/home_stats_row.dart';
import 'widgets/home_ui.dart';
import 'widgets/home_vocab_card.dart';
import 'widgets/home_week_chart.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeCubit>(
      create: (_) => HomeCubit(HomeRepo())..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  final GlobalKey _vocabKey = GlobalKey();
  final GlobalKey _chartKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      alignment: 0.1,
    );
  }

  void _addCourse() =>
      showHomeSheet<void>(context, builder: (_) => const AddCourseSheet());

  void _openCourse(String id) =>
      showHomeSheet<void>(context, builder: (_) => CourseSheet(courseId: id));

  void _logLecture(String id) =>
      showHomeSheet<void>(context, builder: (_) => LectureSheet(courseId: id));

  void _planLecture() {
    final course = context.read<HomeCubit>().state.data.continueCourse;
    if (course == null) {
      _addCourse();
    } else {
      _logLecture(course.id);
    }
  }

  void _openBadges() =>
      showHomeSheet<void>(context, builder: (_) => const BadgesSheet());

  void _openQuiz() =>
      showHomeSheet<void>(context, builder: (_) => const QuizSheet());

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;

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
                  return Center(
                    child: CircularProgressIndicator(color: palette.accent),
                  );
                }
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      const FadeSlideIn(child: HomeHeader()),
                      FadeSlideIn(
                        index: 1,
                        child: HomeStatsRow(
                          onStreakTap: () {
                            final streak = context
                                .read<HomeCubit>()
                                .state
                                .data
                                .streakAt(DateTime.now());
                            homeToast(
                              context,
                              '${strings.n(streak)} ${strings.statStreak}',
                            );
                          },
                          onHoursTap: () => _scrollTo(_chartKey),
                          onBadgesTap: _openBadges,
                        ),
                      ),
                      FadeSlideIn(
                        index: 2,
                        child: HomeContinueCard(
                          onContinue: _logLecture,
                          onAddCourse: _addCourse,
                        ),
                      ),
                      FadeSlideIn(
                        index: 3,
                        child: HomeDailyPlan(
                          onReview: () => _scrollTo(_vocabKey),
                          onLecture: _planLecture,
                          onQuiz: _openQuiz,
                        ),
                      ),
                      FadeSlideIn(
                        index: 4,
                        child: HomeCourses(
                          onAdd: _addCourse,
                          onOpen: _openCourse,
                        ),
                      ),
                      FadeSlideIn(
                        index: 5,
                        child: KeyedSubtree(
                          key: _vocabKey,
                          child: const HomeVocabCard(),
                        ),
                      ),
                      FadeSlideIn(
                        index: 6,
                        child: KeyedSubtree(
                          key: _chartKey,
                          child: const HomeWeekChart(),
                        ),
                      ),
                      FadeSlideIn(
                        index: 6,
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
