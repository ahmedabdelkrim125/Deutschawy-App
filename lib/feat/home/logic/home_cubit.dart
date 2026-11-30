import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/badge_model.dart';
import '../data/models/course_model.dart';
import '../data/models/home_data.dart';
import '../data/models/vocab_word.dart';
import '../data/repo/home_repo.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repo) : super(const HomeState());

  final HomeRepo _repo;

  Future<void> load() async {
    final data = await _repo.load();
    emit(HomeState(loaded: true, data: data));
  }

  // ---- words -------------------------------------------------------------

  VocabWord get currentWord {
    final data = state.data;
    final all = VocabWord.all;
    for (var i = 0; i < all.length; i++) {
      final word = all[(data.wordCursor + i) % all.length];
      if (!data.knownWords.contains(word.id)) return word;
    }
    return all[data.wordCursor % all.length];
  }

  int get wordsLeftToReview =>
      VocabWord.all.length - state.data.knownWords.length;

  /// Called after the user answers the current flash-card.
  Future<void> answerWord({required bool known}) async {
    final now = DateTime.now();
    final word = currentWord;
    var data = state.data;
    final knownWords = [...data.knownWords];
    if (known && !knownWords.contains(word.id)) knownWords.add(word.id);

    final index = VocabWord.all.indexWhere((w) => w.id == word.id);
    data = data.copyWith(
      knownWords: knownWords,
      wordCursor: (index + 1) % VocabWord.all.length,
      reviewDate: dayKey(now),
      reviewedToday: data.reviewedAt(now) + 1,
    );
    await _commit(_touch(data, now), now);
  }

  Future<void> resetWords() async {
    final now = DateTime.now();
    await _commit(state.data.copyWith(knownWords: [], wordCursor: 0), now);
  }

  // ---- courses -----------------------------------------------------------

  Future<void> addCourse({
    required String title,
    required CourseKind kind,
    required int lectures,
    required double hours,
  }) async {
    final now = DateTime.now();
    final course = CourseModel(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim(),
      kind: kind,
      totalLectures: lectures,
      totalHours: hours,
      touchedAt: now.millisecondsSinceEpoch,
    );
    await _commit(
      state.data.copyWith(courses: [...state.data.courses, course]),
      now,
    );
  }

  Future<void> deleteCourse(String id) async {
    final now = DateTime.now();
    await _commit(
      state.data.copyWith(
        courses: state.data.courses.where((c) => c.id != id).toList(),
      ),
      now,
    );
  }

  /// Manual +/- from the course details sheet (no study time recorded).
  Future<void> adjustLectures(String id, int delta) async {
    final now = DateTime.now();
    final courses = [
      for (final c in state.data.courses)
        if (c.id == id)
          c.copyWith(
            doneLectures: (c.doneLectures + delta).clamp(0, c.totalLectures),
          )
        else
          c,
    ];
    await _commit(state.data.copyWith(courses: courses), now);
  }

  /// Finishing a lecture: +1 lecture, adds minutes, marks the daily task, streak.
  Future<void> completeLecture(String id, int minutes) async {
    final now = DateTime.now();
    final key = dayKey(now);
    var data = state.data;
    final courses = [
      for (final c in data.courses)
        if (c.id == id && !c.isFinished)
          c.copyWith(
            doneLectures: c.doneLectures + 1,
            touchedAt: now.millisecondsSinceEpoch,
          )
        else
          c,
    ];
    data = data.copyWith(
      courses: courses,
      minutesByDay: {...data.minutesByDay, key: data.minutesOn(now) + minutes},
      lecturesByDay: {
        ...data.lecturesByDay,
        key: (data.lecturesByDay[key] ?? 0) + 1,
      },
      lectureDoneDate: key,
    );
    await _commit(_touch(data, now), now);
  }

  // ---- quiz / misc -------------------------------------------------------

  Future<void> completeQuiz() async {
    final now = DateTime.now();
    if (state.data.quizDoneAt(now)) return;
    final key = dayKey(now);
    final data = state.data.copyWith(
      quizDoneDate: key,
      minutesByDay: {
        ...state.data.minutesByDay,
        key: state.data.minutesOn(now) + 5,
      },
    );
    await _commit(_touch(data, now), now);
  }

  Future<void> setName(String name) async {
    await _commit(state.data.copyWith(name: name.trim()), DateTime.now());
  }

  void clearCelebrate() => emit(state.copyWith(clearCelebrate: true));

  // ---- internals ---------------------------------------------------------

  HomeData _touch(HomeData data, DateTime now) {
    final today = dayKey(now);
    if (data.lastActive == today) return data;
    final yesterday = dayKey(
      DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1)),
    );
    final next = data.lastActive == yesterday ? data.streak + 1 : 1;
    return data.copyWith(streak: next, lastActive: today);
  }

  Future<void> _commit(HomeData data, DateTime now) async {
    final badges = [...data.badges];
    String? fresh;
    for (final badge in BadgeModel.all) {
      if (!badges.contains(badge.id) && badge.isUnlocked(data, now)) {
        badges.add(badge.id);
        fresh = badge.id;
      }
    }
    final next = data.copyWith(badges: badges);
    emit(state.copyWith(data: next, celebrate: fresh));
    await _repo.save(next);
  }
}
