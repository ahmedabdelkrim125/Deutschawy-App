import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_service.dart';
import '../models/course_model.dart';
import '../models/home_data.dart';

class HomeRepo {
  static const String _key = 'home_data_v1';

  String get _scopedKey => SupabaseService.instance.scopedStorageKey(_key);

  Future<HomeData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final local = _decode(prefs.getString(_scopedKey));

    final client = SupabaseService.instance.client;
    final user = SupabaseService.instance.currentUser;
    if (client == null || user == null) return local;

    try {
      final results = await Future.wait<dynamic>([
        client
            .from('profiles')
            .select('full_name')
            .eq('id', user.id)
            .maybeSingle(),
        client
            .from('user_stats')
            .select()
            .eq('user_id', user.id)
            .maybeSingle(),
        client
            .from('user_manual_courses')
            .select()
            .eq('user_id', user.id)
            .order('touched_at', ascending: false),
      ]).timeout(const Duration(seconds: 10));

      final profileRow = results[0] as Map<String, dynamic>?;
      final statsRow = results[1] as Map<String, dynamic>?;
      final courseRows = List<Map<String, dynamic>>.from(
        results[2] as List? ?? const [],
      );

      final metadataName =
          user.userMetadata?['full_name']?.toString().trim() ?? '';
      final remoteName =
          (profileRow?['full_name'] as String?)?.trim() ?? metadataName;

      if (statsRow == null && courseRows.isEmpty && _hasLocalProgress(local)) {
        final merged = local.name.isEmpty && remoteName.isNotEmpty
            ? local.copyWith(name: remoteName)
            : local;
        await _saveRemote(client, user.id, merged);
        await prefs.setString(_scopedKey, jsonEncode(merged.toJson()));
        return merged;
      }

      final remote = _fromRemote(
        name: remoteName.isNotEmpty ? remoteName : local.name,
        stats: statsRow,
        courseRows: courseRows,
      );
      await prefs.setString(_scopedKey, jsonEncode(remote.toJson()));
      return remote;
    } catch (error) {
      debugPrint('HomeRepo Supabase load fallback to local cache: $error');
      return local;
    }
  }

  Future<void> save(HomeData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scopedKey, jsonEncode(data.toJson()));

    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) return;

    try {
      await _saveRemote(client, userId, data);
    } catch (error) {
      debugPrint('HomeRepo Supabase save warning (queued locally): $error');
    }
  }

  Future<void> _saveRemote(
    SupabaseClient client,
    String userId,
    HomeData data,
  ) async {
    await Future.wait<void>([
      client.from('profiles').upsert({
        'id': userId,
        'full_name': data.name,
      }),
      client.from('user_stats').upsert({
        'user_id': userId,
        'streak': data.streak,
        'last_active': data.lastActive,
        'word_cursor': data.wordCursor,
        'known_words': data.knownWords,
        'review_date': data.reviewDate,
        'reviewed_today': data.reviewedToday,
        'lecture_done_date': data.lectureDoneDate,
        'quiz_done_date': data.quizDoneDate,
        'badges': data.badges,
        'minutes_by_day': data.minutesByDay,
        'lectures_by_day': data.lecturesByDay,
        'saved_vocabulary_count': data.savedVocabularyCount,
      }, onConflict: 'user_id'),
      _syncCourses(client, userId, data.courses),
    ]).timeout(const Duration(seconds: 12));
  }

  Future<void> _syncCourses(
    SupabaseClient client,
    String userId,
    List<CourseModel> courses,
  ) async {
    if (courses.isNotEmpty) {
      final rows = [
        for (final c in courses)
          {
            'user_id': userId,
            'client_course_id': c.id,
            'title': c.title,
            'kind': c.kind.name,
            'total_lectures': c.totalLectures,
            'total_hours': c.totalHours,
            'done_lectures': c.doneLectures,
            'touched_at': c.touchedAt,
          },
      ];
      await client
          .from('user_manual_courses')
          .upsert(rows, onConflict: 'user_id,client_course_id');
    }

    final existing = await client
        .from('user_manual_courses')
        .select('client_course_id')
        .eq('user_id', userId);
    final keepIds = {for (final c in courses) c.id};
    final toDelete = <String>[
      for (final row in existing)
        if (!keepIds.contains(row['client_course_id'] as String))
          row['client_course_id'] as String,
    ];
    if (toDelete.isNotEmpty) {
      await client
          .from('user_manual_courses')
          .delete()
          .eq('user_id', userId)
          .inFilter('client_course_id', toDelete);
    }
  }

  HomeData _decode(String? raw) {
    if (raw == null) return const HomeData();
    try {
      return HomeData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const HomeData();
    }
  }

  bool _hasLocalProgress(HomeData data) =>
      data.courses.isNotEmpty ||
      data.streak > 0 ||
      data.minutesByDay.isNotEmpty ||
      data.knownWords.isNotEmpty ||
      data.badges.isNotEmpty;

  HomeData _fromRemote({
    required String name,
    required Map<String, dynamic>? stats,
    required List<Map<String, dynamic>> courseRows,
  }) {
    Map<String, int> intMap(Object? raw) => {
      for (final entry in ((raw as Map?) ?? const {}).entries)
        entry.key.toString(): (entry.value as num).toInt(),
    };

    final courses = [
      for (final row in courseRows)
        CourseModel(
          id: row['client_course_id'] as String,
          title: row['title'] as String,
          kind: row['kind'] == 'youtube'
              ? CourseKind.youtube
              : CourseKind.course,
          totalLectures: (row['total_lectures'] as num?)?.toInt() ?? 0,
          totalHours: (row['total_hours'] as num?)?.toDouble() ?? 0,
          doneLectures: (row['done_lectures'] as num?)?.toInt() ?? 0,
          touchedAt: (row['touched_at'] as num?)?.toInt() ?? 0,
        ),
    ];

    return HomeData(
      name: name,
      courses: courses,
      savedVocabularyCount:
          (stats?['saved_vocabulary_count'] as num?)?.toInt() ?? 0,
      minutesByDay: intMap(stats?['minutes_by_day']),
      lecturesByDay: intMap(stats?['lectures_by_day']),
      streak: (stats?['streak'] as num?)?.toInt() ?? 0,
      lastActive: stats?['last_active'] as String? ?? '',
      knownWords: List<String>.from(stats?['known_words'] as List? ?? const []),
      wordCursor: (stats?['word_cursor'] as num?)?.toInt() ?? 0,
      reviewDate: stats?['review_date'] as String? ?? '',
      reviewedToday: (stats?['reviewed_today'] as num?)?.toInt() ?? 0,
      lectureDoneDate: stats?['lecture_done_date'] as String? ?? '',
      quizDoneDate: stats?['quiz_done_date'] as String? ?? '',
      badges: List<String>.from(stats?['badges'] as List? ?? const []),
    );
  }
}
