import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../home/logic/home_cubit.dart';
import '../data/models/course_lesson.dart';
import '../data/models/course_track.dart';
import '../data/repo/course_reminder_service.dart';
import '../data/repo/courses_repo.dart';
import 'courses_state.dart';

class CoursesCubit extends Cubit<CoursesState> {
  CoursesCubit(this._repo, this._homeCubit) : super(const CoursesState());

  final CoursesRepo _repo;
  final HomeCubit _homeCubit;
  Timer? _persistTimer;
  Future<void> _writing = Future<void>.value();

  /// Writes the current catalog to disk. Writes are chained so they never
  /// overlap and always finish in order. Call this when leaving the player.
  Future<void> flush() {
    _persistTimer?.cancel();
    _persistTimer = null;
    final snapshot = state.courses;
    _writing = _writing
        .then((_) => _repo.save(snapshot))
        .catchError((Object _) {});
    return _writing;
  }

  void _persistSoon() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(seconds: 2), () => unawaited(flush()));
  }

  @override
  Future<void> close() async {
    await flush();
    return super.close();
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final courses = await _repo.load();
      final needsRefresh = _repo.hasMissingPlaylistLessons(courses);
      emit(
        state.copyWith(loaded: true, loading: needsRefresh, courses: courses),
      );
      if (needsRefresh) await refreshPlaylists(onlyMissing: true);
    } catch (error) {
      emit(
        state.copyWith(loaded: true, loading: false, error: error.toString()),
      );
    }
  }

  Future<void> refreshPlaylists({bool onlyMissing = false}) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      var currentCourses = state.courses;
      if (currentCourses.isEmpty) {
        currentCourses = await _repo.load();
        emit(state.copyWith(loaded: true, courses: currentCourses));
      }
      String? refreshError;
      final courses = await _repo.refreshPlaylists(
        currentCourses,
        onlyMissing: onlyMissing,
        onError: (message) => refreshError = message,
      );
      emit(
        state.copyWith(
          loaded: true,
          loading: false,
          courses: courses,
          error: refreshError,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(loaded: true, loading: false, error: error.toString()),
      );
    }
  }

  Future<CourseImportPreview> analyzeCourseUrl(String url) =>
      _repo.analyzeCourseUrl(url);

  Future<void> addAnalyzedCourse({
    required String title,
    required CourseImportPreview preview,
    required bool smartSplit,
    required String localeCode,
  }) async {
    emit(state.copyWith(saving: true, clearError: true));
    try {
      final course = _repo.buildCustomCourse(
        title: title,
        preview: preview,
        smartSplit: smartSplit,
        localeCode: localeCode,
      );
      final courses = [...state.courses, course];
      await _repo.save(courses);
      emit(state.copyWith(courses: courses, saving: false));
    } catch (error) {
      emit(state.copyWith(saving: false, error: error.toString()));
      rethrow;
    }
  }

  Future<void> addCourse({
    required String title,
    required String url,
    bool smartSplit = true,
    String localeCode = 'ar',
  }) async {
    emit(state.copyWith(saving: true, clearError: true));
    try {
      final course = await _repo.addFromYoutube(
        title: title,
        url: url,
        smartSplit: smartSplit,
        localeCode: localeCode,
      );
      final courses = [...state.courses, course];
      await _repo.save(courses);
      emit(state.copyWith(courses: courses, saving: false));
    } catch (error) {
      emit(state.copyWith(saving: false, error: error.toString()));
      rethrow;
    }
  }

  Future<void> recordWatchProgress({
    required String courseId,
    required String levelId,
    required String lessonId,
    required int watchedSeconds,
    required int durationSeconds,
  }) async {
    final (course, levelIndex, lessonIndex, lesson) = _findLesson(
      courseId,
      levelId,
      lessonId,
    );
    if (lesson.isCompleted || lesson.isLocked) return;
    final suppliedDuration = durationSeconds > 0
        ? durationSeconds
        : lesson.durationSeconds;
    final duration = suppliedDuration < lesson.watchedSeconds
        ? lesson.watchedSeconds
        : suppliedDuration;
    final watched = watchedSeconds
        .clamp(lesson.watchedSeconds, duration)
        .toInt();
    if (watched == lesson.watchedSeconds &&
        duration == lesson.durationSeconds) {
      return;
    }
    await _replaceLesson(
      course,
      levelIndex,
      lessonIndex,
      lesson.copyWith(watchedSeconds: watched, durationSeconds: duration),
    );
  }

  Future<void> recordPlayback({
    required String courseId,
    required String levelId,
    required String lessonId,
    required String segments,
    required int watchedSeconds,
    required int resumeSeconds,
    required int durationSeconds,
  }) async {
    final (course, levelIndex, lessonIndex, lesson) = _findLesson(
      courseId,
      levelId,
      lessonId,
    );
    if (lesson.isLocked) return;
    final touched = DateTime.now().millisecondsSinceEpoch;
    if (lesson.isCompleted) {
      await _replaceLesson(
        course,
        levelIndex,
        lessonIndex,
        lesson.copyWith(resumeSeconds: resumeSeconds, touchedAt: touched),
        immediate: false,
      );
      return;
    }
    final duration = durationSeconds > 0
        ? durationSeconds
        : lesson.durationSeconds;
    var watched = watchedSeconds < 0 ? 0 : watchedSeconds;
    if (duration > 0 && watched > duration) watched = duration;
    if (watched < lesson.watchedSeconds) watched = lesson.watchedSeconds;
    await _replaceLesson(
      course,
      levelIndex,
      lessonIndex,
      lesson.copyWith(
        durationSeconds: duration,
        watchedSeconds: watched,
        segments: segments,
        resumeSeconds: resumeSeconds,
        touchedAt: touched,
      ),
      immediate: false,
    );
  }

  Future<void> addStudyMinutes(int minutes) => _homeCubit.addStudyMinutes(minutes);

  Future<bool> submitLessonQuiz({
    required String courseId,
    required String levelId,
    required String lessonId,
    required int scorePercent,
  }) async {
    if (scorePercent < 0 || scorePercent > 100) {
      throw RangeError.range(scorePercent, 0, 100, 'scorePercent');
    }
    final (course, levelIndex, lessonIndex, lesson) = _findLesson(
      courseId,
      levelId,
      lessonId,
    );
    if (lesson.isLocked) throw StateError('This lesson is locked.');
    if (lesson.isCompleted) return true;
    if (!lesson.hasWatchedEnough) {
      throw StateError('Watch at least 90% of the lesson before its quiz.');
    }

    final passed = lesson.acceptsQuizScore(scorePercent);
    final updatedLesson = lesson.copyWith(
      quizAttempts: lesson.quizAttempts + 1,
      bestQuizPercent: scorePercent > lesson.bestQuizPercent
          ? scorePercent
          : lesson.bestQuizPercent,
      isCompleted: passed,
    );
    final updatedCourse = await _replaceLesson(
      course,
      levelIndex,
      lessonIndex,
      updatedLesson,
    );

    if (passed) {
      await _homeCubit.completeTrackedCourseLesson(
        courseId: course.id,
        title: course.title,
        totalLectures: updatedCourse.totalLessons,
        totalHours: updatedCourse.totalHours,
        minutes: 0,
      );
    }
    return passed;
  }

  Future<CourseTrack> _replaceLesson(
    CourseTrack course,
    int levelIndex,
    int lessonIndex,
    CourseLesson updatedLesson, {
    bool immediate = true,
  }) async {
    final levels = [...course.levels];
    final lessons = [...levels[levelIndex].lessons];
    lessons[lessonIndex] = updatedLesson;
    levels[levelIndex] = levels[levelIndex].copyWith(lessons: lessons);
    final updatedCourse = course.copyWith(levels: levels).withSequentialLocks();
    final courses = [
      for (final item in state.courses)
        if (item.id == course.id) updatedCourse else item,
    ];
    // Update the UI first; the disk write must never block a frame.
    emit(state.copyWith(courses: courses, clearError: true));
    if (immediate) {
      await flush();
    } else {
      _persistSoon();
    }
    return updatedCourse;
  }

  (CourseTrack, int, int, CourseLesson) _findLesson(
    String courseId,
    String levelId,
    String lessonId,
  ) {
    final course = state.courses.firstWhere(
      (item) => item.id == courseId,
      orElse: () => throw StateError('Course was not found.'),
    );
    final levelIndex = course.levels.indexWhere((item) => item.id == levelId);
    if (levelIndex == -1) throw StateError('Course level was not found.');
    final lessonIndex = course.levels[levelIndex].lessons.indexWhere(
      (item) => item.id == lessonId,
    );
    if (lessonIndex == -1) throw StateError('Course lesson was not found.');
    return (
      course,
      levelIndex,
      lessonIndex,
      course.levels[levelIndex].lessons[lessonIndex],
    );
  }

  Future<bool> deleteCourse(String courseId) async {
    final target = courseById(courseId);
    if (target == null || target.isBuiltIn) return false;
    final courses = state.courses
        .where((course) => course.id != courseId)
        .toList();
    await _repo.save(courses);
    await CourseReminderService.instance.removeCourseReminder(courseId);
    await _homeCubit.deleteCourse(courseId);
    emit(state.copyWith(courses: courses));
    return true;
  }

  CourseTrack? courseById(String courseId) {
    for (final course in state.courses) {
      if (course.id == courseId) return course;
    }
    return null;
  }

  CourseLesson? lessonById({
    required String courseId,
    required String levelId,
    required String lessonId,
  }) {
    final course = courseById(courseId);
    if (course == null) return null;
    for (final level in course.levels) {
      if (level.id != levelId) continue;
      for (final lesson in level.lessons) {
        if (lesson.id == lessonId) return lesson;
      }
    }
    return null;
  }
}
