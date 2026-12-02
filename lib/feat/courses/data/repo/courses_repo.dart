import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../course_catalog.dart';
import '../models/course_level.dart';
import '../models/course_lesson.dart';
import '../models/course_track.dart';
import '../youtube_course_url.dart';
import '../youtube_playlist_parser.dart';

class CoursesRepo {
  static const String _storageKey = 'courses_feature_v1';
  static const String _bundledCatalogPath =
      'assets/courses/course_lessons.json';

  Future<List<CourseTrack>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final bundledLessons = _readBundledLessons(
      await rootBundle.loadString(_bundledCatalogPath),
    );
    final raw = preferences.getString(_storageKey);
    final stored = raw == null
        ? <CourseTrack>[]
        : [
            for (final item in jsonDecode(raw) as List)
              CourseTrack.fromJson(Map<String, dynamic>.from(item as Map)),
          ];
    final storedById = {for (final course in stored) course.id: course};
    final courses = [
      for (final catalogCourse in CourseCatalog.builtIns)
        _mergeBuiltIn(
          catalogCourse,
          storedById.remove(catalogCourse.id),
          bundledLessons,
        ),
      ...storedById.values,
    ].map((course) => course.withSequentialLocks()).toList();
    await save(courses);
    return courses;
  }

  Map<String, List<CourseLesson>> _readBundledLessons(String raw) {
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return {
      for (final entry in decoded.entries)
        entry.key: [
          for (final lesson in entry.value as List)
            CourseLesson.fromJson(Map<String, dynamic>.from(lesson as Map)),
        ],
    };
  }

  CourseTrack _mergeBuiltIn(
    CourseTrack catalog,
    CourseTrack? stored,
    Map<String, List<CourseLesson>> bundledLessons,
  ) {
    final storedLevels = {
      for (final level in stored?.levels ?? const <CourseLevel>[])
        level.id: level,
    };
    return catalog.copyWith(
      levels: [
        for (final level in catalog.levels)
          _mergeLevel(
            level,
            storedLevels[level.id],
            bundledLessons[level.id] ?? const [],
          ),
      ],
    );
  }

  CourseLevel _mergeLevel(
    CourseLevel catalog,
    CourseLevel? stored,
    List<CourseLesson> bundled,
  ) {
    final storedLessons = {
      for (final lesson in stored?.lessons ?? const <CourseLesson>[])
        lesson.videoId: lesson,
    };
    final merged = <CourseLesson>[];
    for (final lesson in bundled) {
      final previous = storedLessons.remove(lesson.videoId);
      merged.add(
        previous == null
            ? lesson
            : lesson.copyWith(
                title: previous.title,
                durationSeconds: previous.durationSeconds > 0
                    ? previous.durationSeconds
                    : lesson.durationSeconds,
                isCompleted: previous.isCompleted,
                watchedSeconds: previous.watchedSeconds,
                quizAttempts: previous.quizAttempts,
                bestQuizPercent: previous.bestQuizPercent,
                segments: previous.segments,
                resumeSeconds: previous.resumeSeconds,
                touchedAt: previous.touchedAt,
              ),
      );
    }
    merged.addAll(storedLessons.values);
    return catalog.copyWith(
      sourceUrl: stored?.sourceUrl ?? catalog.sourceUrl,
      lessons: merged.isNotEmpty ? merged : stored?.lessons ?? catalog.lessons,
    );
  }

  Future<void> save(List<CourseTrack> courses) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode([for (final course in courses) course.toJson()]),
    );
  }

  bool hasMissingPlaylistLessons(List<CourseTrack> courses) => courses.any(
    (course) => course.levels.any(
      (level) => level.playlistUrl != null && level.lessons.isEmpty,
    ),
  );

  Future<List<CourseTrack>> refreshPlaylists(
    List<CourseTrack> courses, {
    bool onlyMissing = false,
    void Function(String message)? onError,
  }) async {
    final youtube = YoutubeExplode();
    final errors = <String>[];
    try {
      final refreshed = <CourseTrack>[];
      for (final course in courses) {
        final levels = <CourseLevel>[];
        for (final level in course.levels) {
          if (level.playlistUrl == null ||
              (onlyMissing && level.lessons.isNotEmpty)) {
            levels.add(level);
            continue;
          }
          try {
            final fetched = await _playlistLessons(youtube, level);
            levels.add(level.copyWith(lessons: fetched));
          } catch (error) {
            errors.add('${level.title}: $error');
            levels.add(level);
          }
        }
        refreshed.add(course.copyWith(levels: levels).withSequentialLocks());
      }
      await save(refreshed);
      if (errors.isNotEmpty) onError?.call(errors.join('\n'));
      return refreshed;
    } finally {
      youtube.close();
    }
  }

  Future<CourseTrack> addFromYoutube({
    required String title,
    required String url,
  }) async {
    final uri = YoutubeCourseUrl.tryParse(url);
    if (uri == null) {
      throw const FormatException(
        'Enter a valid YouTube video or playlist URL.',
      );
    }
    final youtube = YoutubeExplode();
    try {
      final playlistId = YoutubeCourseUrl.playlistId(uri);
      final level = playlistId == null
          ? await _singleVideoLevel(youtube, uri)
          : await _playlistLevel(
              youtube,
              'custom-level',
              'المحتوى',
              playlistId,
              url,
            );
      if (level.lessons.isEmpty) {
        throw const FormatException(
          'The YouTube URL contains no playable videos.',
        );
      }
      final now = DateTime.now().microsecondsSinceEpoch;
      return CourseTrack(
        id: 'custom-$now',
        title: title.trim(),
        subtitle: 'YouTube',
        levels: [level.withUnlockedLessons()],
      );
    } finally {
      youtube.close();
    }
  }

  Future<List<CourseLesson>> _playlistLessons(
    YoutubeExplode youtube,
    CourseLevel level,
  ) async {
    final playlistId = Uri.parse(level.playlistUrl!).queryParameters['list'];
    if (playlistId == null || playlistId.isEmpty) {
      throw FormatException('Invalid playlist URL: ${level.playlistUrl}');
    }

    CourseLevel fetched;
    try {
      fetched = await _playlistLevelFromHtml(
        level.id,
        level.title,
        playlistId,
        level.playlistUrl!,
      );
    } catch (htmlError) {
      try {
        fetched = await _playlistLevel(
          youtube,
          level.id,
          level.title,
          playlistId,
          level.playlistUrl!,
        );
      } catch (youtubeError) {
        throw StateError(
          'Could not load playlist $playlistId. '
          'Page parser: $htmlError; YouTube parser: $youtubeError',
        );
      }
    }

    final previous = {
      for (final lesson in level.lessons) lesson.videoId: lesson,
    };
    var lessons = [
      for (final lesson in fetched.lessons)
        lesson.copyWith(
          isCompleted: previous[lesson.videoId]?.isCompleted ?? false,
          watchedSeconds: previous[lesson.videoId]?.watchedSeconds ?? 0,
          quizAttempts: previous[lesson.videoId]?.quizAttempts ?? 0,
          bestQuizPercent: previous[lesson.videoId]?.bestQuizPercent ?? 0,
          segments: previous[lesson.videoId]?.segments ?? '',
          resumeSeconds: previous[lesson.videoId]?.resumeSeconds ?? 0,
          touchedAt: previous[lesson.videoId]?.touchedAt ?? 0,
        ),
    ];

    if (level.id.startsWith('dw-')) {
      final targetLevel = level.id.substring('dw-'.length).toLowerCase();
      final episodes = lessons.where((lesson) {
        final title = lesson.title.toLowerCase();
        final episodeLevel = RegExp(r'\((a1|a2|b1)\)').firstMatch(title);
        final isEpisode =
            episodeLevel?.group(1) == targetLevel &&
            RegExp(r'\b(?:folge|episode)\s*\d+').hasMatch(title);
        final isRecap = title.contains('rückblick $targetLevel');
        return isEpisode || isRecap;
      }).toList();
      if (episodes.isNotEmpty) lessons = episodes;
    }

    lessons = _sortNumberedLessons(lessons);
    if (level.id == 'hend-a1-core') {
      const openingLessons = {
        'WMvCXVorOsg': 'أساسيات اللغة الألمانية - الجزء الأول',
        'UuDS2hFTwtc': 'أساسيات اللغة الألمانية - الجزء الثاني',
      };
      final ordered = <CourseLesson>[];
      for (final entry in openingLessons.entries) {
        var lesson = lessons
            .where((item) => item.videoId == entry.key)
            .firstOrNull;
        if (lesson == null) {
          lesson = CourseLesson(
            id: entry.key,
            videoId: entry.key,
            title: entry.value,
            durationSeconds: entry.key == 'WMvCXVorOsg' ? 9534 : 9120,
          );
        } else {
          lessons.removeWhere((item) => item.videoId == entry.key);
          lesson = lesson.copyWith(title: entry.value);
        }
        ordered.add(lesson);
      }
      lessons = [...ordered, ...lessons];
    }

    return CourseLevel(
      id: level.id,
      title: level.title,
      playlistUrl: level.playlistUrl,
      sourceUrl: level.sourceUrl,
      lessons: lessons,
    ).withUnlockedLessons().lessons;
  }

  Future<CourseLevel> _playlistLevel(
    YoutubeExplode youtube,
    String levelId,
    String levelTitle,
    String playlistId,
    String playlistUrl,
  ) async {
    final videos = <CourseLesson>[];
    await for (final video in youtube.playlists.getVideos(playlistId)) {
      videos.add(
        CourseLesson(
          id: video.id.value,
          videoId: video.id.value,
          title: video.title,
          durationSeconds: video.duration?.inSeconds ?? 0,
        ),
      );
    }
    if (videos.isEmpty) {
      throw StateError('The YouTube client returned no videos.');
    }
    return CourseLevel(
      id: levelId,
      title: levelTitle,
      playlistUrl: playlistUrl,
      lessons: videos,
    );
  }

  Future<CourseLevel> _playlistLevelFromHtml(
    String levelId,
    String levelTitle,
    String playlistId,
    String playlistUrl,
  ) async {
    final response = await http.get(
      Uri.https('www.youtube.com', '/playlist', {'list': playlistId}),
      headers: const {'User-Agent': 'Mozilla/5.0'},
    );
    if (response.statusCode != 200) {
      throw StateError('YouTube returned HTTP ${response.statusCode}.');
    }

    return CourseLevel(
      id: levelId,
      title: levelTitle,
      playlistUrl: playlistUrl,
      lessons: YoutubePlaylistParser.parse(response.body),
    );
  }

  List<CourseLesson> _sortNumberedLessons(List<CourseLesson> lessons) {
    final indexed = <({int index, int number, CourseLesson lesson})>[];
    for (var index = 0; index < lessons.length; index++) {
      final match = RegExp(
        r'(?:folge|episode|lesson|part|الجزء|الدرس)\s*#?\s*(\d+)',
        caseSensitive: false,
      ).firstMatch(lessons[index].title);
      final number = int.tryParse(match?.group(1) ?? '');
      if (number != null) {
        indexed.add((index: index, number: number, lesson: lessons[index]));
      }
    }
    if (indexed.length < lessons.length * .8 ||
        indexed.map((item) => item.number).toSet().length != indexed.length) {
      return lessons;
    }
    indexed.sort((a, b) {
      final order = a.number.compareTo(b.number);
      return order == 0 ? a.index.compareTo(b.index) : order;
    });
    final sortedLessons = [for (final item in indexed) item.lesson];
    var sortedIndex = 0;
    return [
      for (final lesson in lessons)
        if (RegExp(
          r'(?:folge|episode|lesson|part|الجزء|الدرس)\s*#?\s*\d+',
          caseSensitive: false,
        ).hasMatch(lesson.title))
          sortedLessons[sortedIndex++]
        else
          lesson,
    ];
  }

  Future<CourseLevel> _singleVideoLevel(YoutubeExplode youtube, Uri uri) async {
    final videoId = YoutubeCourseUrl.videoId(uri);
    if (videoId == null || videoId.isEmpty) {
      throw const FormatException(
        'The URL does not contain a YouTube video ID.',
      );
    }
    final video = await youtube.videos.get(videoId);
    return CourseLevel(
      id: 'custom-level',
      title: 'المحتوى',
      lessons: [
        CourseLesson(
          id: video.id.value,
          videoId: video.id.value,
          title: video.title,
          durationSeconds: video.duration?.inSeconds ?? 0,
          isLocked: false,
        ),
      ],
    );
  }
}
