import '../data/models/course_track.dart';

class CoursesState {
  const CoursesState({
    this.loaded = false,
    this.loading = false,
    this.saving = false,
    this.courses = const [],
    this.error,
  });

  final bool loaded;
  final bool loading;
  final bool saving;
  final List<CourseTrack> courses;
  final String? error;

  CoursesState copyWith({
    bool? loaded,
    bool? loading,
    bool? saving,
    List<CourseTrack>? courses,
    String? error,
    bool clearError = false,
  }) {
    return CoursesState(
      loaded: loaded ?? this.loaded,
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      courses: courses ?? this.courses,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
