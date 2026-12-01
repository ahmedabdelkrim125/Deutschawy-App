import 'package:deutschawy/feat/courses/data/youtube_course_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts playlist URLs with or without a scheme', () {
    final withScheme = YoutubeCourseUrl.tryParse(
      'https://www.youtube.com/playlist?list=PL123',
    );
    final withoutScheme = YoutubeCourseUrl.tryParse(
      'youtube.com/playlist?list=PL123',
    );

    expect(YoutubeCourseUrl.playlistId(withScheme!), 'PL123');
    expect(YoutubeCourseUrl.playlistId(withoutScheme!), 'PL123');
  });

  test('extracts IDs from watch, short, shorts, embed, and live URLs', () {
    final urls = {
      'https://www.youtube.com/watch?v=video123': 'video123',
      'youtu.be/video123': 'video123',
      'https://youtube.com/shorts/video123': 'video123',
      'https://www.youtube.com/embed/video123': 'video123',
      'https://youtube.com/live/video123': 'video123',
    };

    for (final entry in urls.entries) {
      final uri = YoutubeCourseUrl.tryParse(entry.key);
      expect(uri, isNotNull, reason: entry.key);
      expect(YoutubeCourseUrl.videoId(uri!), entry.value, reason: entry.key);
    }
  });

  test('rejects non-YouTube and incomplete URLs', () {
    expect(
      YoutubeCourseUrl.tryParse('https://example.com/watch?v=123'),
      isNull,
    );
    expect(
      YoutubeCourseUrl.tryParse('https://youtube.com/channel/abc'),
      isNull,
    );
    expect(YoutubeCourseUrl.tryParse('not a URL'), isNull);
  });
}
