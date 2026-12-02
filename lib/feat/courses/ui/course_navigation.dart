import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/course_lesson.dart';
import '../logic/courses_cubit.dart';
import 'course_details_screen.dart';
import 'youtube_video_screen.dart';

Route<T> courseRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, .04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

void openCourse(BuildContext context, String courseId) {
  final cubit = context.read<CoursesCubit>();
  Navigator.of(context).push(
    courseRoute<void>(
      BlocProvider.value(
        value: cubit,
        child: CourseDetailsScreen(courseId: courseId),
      ),
    ),
  );
}

void openLesson(
  BuildContext context, {
  required String courseId,
  required String levelId,
  required CourseLesson lesson,
  bool replace = false,
}) {
  final cubit = context.read<CoursesCubit>();
  final route = courseRoute<void>(
    BlocProvider.value(
      value: cubit,
      child: YoutubeVideoScreen(
        courseId: courseId,
        levelId: levelId,
        lesson: lesson,
      ),
    ),
  );
  if (replace) {
    Navigator.of(context).pushReplacement(route);
  } else {
    Navigator.of(context).push(route);
  }
}
