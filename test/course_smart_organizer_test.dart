import 'package:deutschawy/feat/courses/data/course_smart_organizer.dart';
import 'package:deutschawy/feat/courses/data/models/course_lesson.dart';
import 'package:deutschawy/feat/courses/data/repo/courses_repo.dart';
import 'package:deutschawy/feat/courses/data/youtube_course_url.dart';
import 'package:deutschawy/feat/courses/data/youtube_playlist_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tryParseSmart detects playlist, video, and channel handles', () {
    final playlist = YoutubeCourseUrl.tryParseSmart(
      'https://youtube.com/playlist?list=PLabc123',
    );
    final video = YoutubeCourseUrl.tryParseSmart('youtu.be/vid999');
    final channel = YoutubeCourseUrl.tryParseSmart(
      'https://www.youtube.com/@LearnGerman',
    );

    expect(playlist?.kind, YoutubeLinkKind.playlist);
    expect(video?.kind, YoutubeLinkKind.video);
    expect(channel?.kind, YoutubeLinkKind.channel);
    expect(
      YoutubeCourseUrl.channelIdentifier(channel!.uri),
      '@LearnGerman',
    );
  });

  test('extractPlaylistTitle extracts clean title from YouTube HTML', () {
    const html = '''
      <html><head><title>German A1 Complete Course - YouTube</title></head>
      <body>var ytInitialData = {"contents":[]};</body></html>
    ''';

    expect(
      YoutubePlaylistParser.extractPlaylistTitle(html),
      'German A1 Complete Course',
    );
  });

  test('CourseSmartOrganizer groups lessons by detected CEFR levels', () {
    final lessons = [
      const CourseLesson(id: '3', title: 'B1 Conversation', videoId: 'v3', durationSeconds: 600),
      const CourseLesson(id: '1', title: 'A1 Alphabet', videoId: 'v1', durationSeconds: 500),
      const CourseLesson(id: '2', title: 'A2 Past Tense', videoId: 'v2', durationSeconds: 550),
    ];

    final result = CourseSmartOrganizer.organize(
      rawLessons: lessons,
      localeCode: 'ar',
    );

    expect(result.strategyLabel, 'cefr');
    expect(result.levels.map((l) => l.title), [
      'المستوى A1',
      'المستوى A2',
      'المستوى B1',
    ]);
  });

  test('CourseSmartOrganizer splits flat long playlists into progressive stages', () {
    final lessons = [
      for (var i = 12; i >= 1; i--)
        CourseLesson(
          id: 'id-$i',
          title: 'الدرس $i',
          videoId: 'v-$i',
          durationSeconds: 300,
        ),
    ];

    final result = CourseSmartOrganizer.organize(
      rawLessons: lessons,
      localeCode: 'ar',
    );

    expect(result.strategyLabel, 'stages');
    expect(result.levels.length, 2);
    expect(result.levels.first.lessons.first.title, 'الدرس 1');
    expect(result.levels.first.lessons.length, 6);
    expect(result.levels.last.lessons.length, 6);
  });

  test('CoursesRepo.buildCustomCourse builds track with sequential locks', () {
    final repo = CoursesRepo();
    const preview = CourseImportPreview(
      detectedTitle: 'كورس ألماني شامل',
      kind: YoutubeLinkKind.playlist,
      playlistUrl: 'https://www.youtube.com/playlist?list=PL123',
      lessons: [
        CourseLesson(id: '1', title: 'A1 Lesson 1', videoId: 'v1', durationSeconds: 400),
        CourseLesson(id: '2', title: 'A2 Lesson 2', videoId: 'v2', durationSeconds: 450),
      ],
    );

    final track = repo.buildCustomCourse(
      title: '',
      preview: preview,
      smartSplit: true,
      localeCode: 'ar',
    );

    expect(track.title, 'كورس ألماني شامل');
    expect(track.levels.length, 2);
    expect(track.levels[0].lessons[0].isLocked, isFalse);
    expect(track.levels[1].lessons[0].isLocked, isTrue);
  });
}
