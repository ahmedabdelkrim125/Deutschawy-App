import 'models/course_lesson.dart';
import 'models/course_level.dart';

class CourseOrganizationResult {
  const CourseOrganizationResult({
    required this.lessons,
    required this.levels,
    required this.strategyLabel,
  });

  final List<CourseLesson> lessons;
  final List<CourseLevel> levels;
  final String strategyLabel;
}

class CourseSmartOrganizer {
  const CourseSmartOrganizer._();

  static final RegExp _lessonNumberPattern = RegExp(
    r'(?:folge|episode|lesson|lektion|part|teil|kapitel|unit|modul|module|الحلقة|الدرس|الجزء)\s*#?\s*(\d+)|^\s*#?(\d+)\s*[-–.:|)]',
    caseSensitive: false,
  );

  static final RegExp _cefrPattern = RegExp(
    r'(?<![a-z0-9])(A1|A2|B1|B2|C1|C2)(?![a-z0-9])',
    caseSensitive: false,
  );

  static final RegExp _unitPattern = RegExp(
    r'(?:unit|module|modul|kapitel|section|week|level|الوحدة|القسم|المرحلة|المستوى|الأسبوع)\s*#?\s*(\d+)',
    caseSensitive: false,
  );

  static CourseOrganizationResult organize({
    required List<CourseLesson> rawLessons,
    required String localeCode,
    String? playlistUrl,
    bool smartSplit = true,
  }) {
    final deduped = _dedupe(rawLessons);
    final sorted = sortNumberedLessons(deduped);

    if (!smartSplit || sorted.length <= 1) {
      return CourseOrganizationResult(
        lessons: sorted,
        levels: [
          CourseLevel(
            id: 'custom-stage-1',
            title: _singleLabel(localeCode),
            playlistUrl: playlistUrl,
            lessons: sorted,
          ).withUnlockedLessons(),
        ],
        strategyLabel: 'single',
      );
    }

    // 1. CEFR level grouping (A1, A2, B1, B2, C1, C2)
    final cefrLevels = _groupByCefr(sorted, localeCode, playlistUrl);
    if (cefrLevels != null) {
      return CourseOrganizationResult(
        lessons: sorted,
        levels: cefrLevels,
        strategyLabel: 'cefr',
      );
    }

    // 2. Unit / Module / Kapitel grouping
    final unitLevels = _groupByUnits(sorted, localeCode, playlistUrl);
    if (unitLevels != null) {
      return CourseOrganizationResult(
        lessons: sorted,
        levels: unitLevels,
        strategyLabel: 'units',
      );
    }

    // 3. Balanced progressive pacing split for longer playlists (>= 8 lessons)
    if (sorted.length >= 8) {
      final chunkSize = sorted.length <= 16
          ? 6
          : sorted.length <= 40
          ? 8
          : 10;
      final levels = <CourseLevel>[];
      var stage = 1;
      for (var start = 0; start < sorted.length; start += chunkSize) {
        final end = (start + chunkSize).clamp(0, sorted.length);
        final slice = sorted.sublist(start, end);
        levels.add(
          CourseLevel(
            id: 'custom-stage-$stage',
            title: _stageTitle(stage, start + 1, end, localeCode),
            playlistUrl: stage == 1 ? playlistUrl : null,
            lessons: slice,
          ),
        );
        stage++;
      }
      return CourseOrganizationResult(
        lessons: sorted,
        levels: levels,
        strategyLabel: 'stages',
      );
    }

    // 4. Short focused course (< 8 lessons)
    return CourseOrganizationResult(
      lessons: sorted,
      levels: [
        CourseLevel(
          id: 'custom-stage-1',
          title: _singleLabel(localeCode),
          playlistUrl: playlistUrl,
          lessons: sorted,
        ).withUnlockedLessons(),
      ],
      strategyLabel: 'compact',
    );
  }

  static List<CourseLesson> _dedupe(List<CourseLesson> lessons) {
    final seen = <String>{};
    return [
      for (final lesson in lessons)
        if (seen.add(lesson.videoId)) lesson,
    ];
  }

  static List<CourseLesson> sortNumberedLessons(List<CourseLesson> lessons) {
    if (lessons.length < 2) return lessons;
    final indexed = <({int index, int number, CourseLesson lesson})>[];
    for (var i = 0; i < lessons.length; i++) {
      final match = _lessonNumberPattern.firstMatch(lessons[i].title);
      final rawNum = match?.group(1) ?? match?.group(2);
      final num = int.tryParse(rawNum ?? '');
      if (num != null) {
        indexed.add((index: i, number: num, lesson: lessons[i]));
      }
    }
    if (indexed.length < lessons.length * 0.7 ||
        indexed.map((e) => e.number).toSet().length != indexed.length) {
      return lessons;
    }
    indexed.sort((a, b) {
      final cmp = a.number.compareTo(b.number);
      return cmp == 0 ? a.index.compareTo(b.index) : cmp;
    });
    final sortedItems = [for (final item in indexed) item.lesson];
    var cursor = 0;
    return [
      for (final lesson in lessons)
        if (_lessonNumberPattern.hasMatch(lesson.title))
          sortedItems[cursor++]
        else
          lesson,
    ];
  }

  static List<CourseLevel>? _groupByCefr(
    List<CourseLesson> lessons,
    String localeCode,
    String? playlistUrl,
  ) {
    const order = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    final buckets = <String, List<CourseLesson>>{};
    final intro = <CourseLesson>[];

    for (final lesson in lessons) {
      final match = _cefrPattern.firstMatch(lesson.title);
      if (match == null) {
        intro.add(lesson);
      } else {
        final code = match.group(1)!.toUpperCase();
        buckets.putIfAbsent(code, () => []).add(lesson);
      }
    }

    if (buckets.length < 2 ||
        (lessons.length - intro.length) < lessons.length * 0.4) {
      return null;
    }

    final levels = <CourseLevel>[];
    if (intro.isNotEmpty) {
      levels.add(
        CourseLevel(
          id: 'custom-cefr-intro',
          title: _introLabel(localeCode),
          lessons: intro,
        ),
      );
    }
    for (final code in order) {
      final group = buckets[code];
      if (group == null || group.isEmpty) continue;
      levels.add(
        CourseLevel(
          id: 'custom-cefr-${code.toLowerCase()}',
          title: _cefrTitle(code, localeCode),
          playlistUrl: levels.isEmpty ? playlistUrl : null,
          lessons: group,
        ),
      );
    }
    return levels;
  }

  static List<CourseLevel>? _groupByUnits(
    List<CourseLesson> lessons,
    String localeCode,
    String? playlistUrl,
  ) {
    final buckets = <int, List<CourseLesson>>{};
    final extras = <CourseLesson>[];

    for (final lesson in lessons) {
      final match = _unitPattern.firstMatch(lesson.title);
      final num = int.tryParse(match?.group(1) ?? '');
      if (num == null) {
        extras.add(lesson);
      } else {
        buckets.putIfAbsent(num, () => []).add(lesson);
      }
    }

    if (buckets.length < 2 ||
        (lessons.length - extras.length) < lessons.length * 0.4) {
      return null;
    }

    final unitNumbers = buckets.keys.toList()..sort();
    final levels = <CourseLevel>[];
    if (extras.isNotEmpty) {
      levels.add(
        CourseLevel(
          id: 'custom-unit-intro',
          title: _introLabel(localeCode),
          lessons: extras,
        ),
      );
    }
    for (final num in unitNumbers) {
      levels.add(
        CourseLevel(
          id: 'custom-unit-$num',
          title: _unitTitle(num, localeCode),
          playlistUrl: levels.isEmpty ? playlistUrl : null,
          lessons: buckets[num]!,
        ),
      );
    }
    return levels;
  }

  static String _singleLabel(String localeCode) => switch (localeCode) {
    'ar' => 'المحتوى الأساسي',
    'de' => 'Kursinhalt',
    _ => 'Course Content',
  };

  static String _introLabel(String localeCode) => switch (localeCode) {
    'ar' => 'البداية والأساسيات',
    'de' => 'Einführung',
    _ => 'Getting Started',
  };

  static String _cefrTitle(String code, String localeCode) => switch (localeCode) {
    'ar' => 'المستوى $code',
    'de' => 'Niveau $code',
    _ => 'Level $code',
  };

  static String _unitTitle(int num, String localeCode) => switch (localeCode) {
    'ar' => 'الوحدة $num',
    'de' => 'Einheit $num',
    _ => 'Unit $num',
  };

  static String _stageTitle(
    int stage,
    int from,
    int to,
    String localeCode,
  ) {
    final namesAr = [
      'البداية',
      'التأسيس',
      'التطوير',
      'التطبيق',
      'التعمّق',
      'الإتقان',
    ];
    return switch (localeCode) {
      'ar' =>
        stage <= namesAr.length
            ? 'المرحلة $stage: ${namesAr[stage - 1]} ($from–$to)'
            : 'المرحلة $stage ($from–$to)',
      'de' => 'Abschnitt $stage ($from–$to)',
      _ => 'Stage $stage ($from–$to)',
    };
  }
}
