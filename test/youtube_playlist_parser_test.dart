import 'package:deutschawy/feat/courses/data/youtube_playlist_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses current lockup playlist entries and long durations', () {
    const html = r'''
      var ytInitialData = {
        "contents": [{
          "lockupViewModel": {
            "contentId": "WMvCXVorOsg",
            "metadata": {
              "lockupMetadataViewModel": {
                "title": {"content": "Lesson {one}"}
              }
            },
            "contentImage": {
              "thumbnailViewModel": {
                "overlays": [{
                  "thumbnailOverlayTimeStatusRenderer": {
                    "text": {"simpleText": "2:38:54"}
                  }
                }]
              }
            }
          }
        }]
      };</script>
    ''';

    final lessons = YoutubePlaylistParser.parse(html);

    expect(lessons, hasLength(1));
    expect(lessons.single.videoId, 'WMvCXVorOsg');
    expect(lessons.single.title, 'Lesson {one}');
    expect(lessons.single.durationSeconds, 9534);
  });

  test('parses legacy playlist renderer titles and localized timestamps', () {
    const html = r'''
      ytInitialData = {
        "items": [{
          "playlistVideoRenderer": {
            "videoId": "video-2",
            "title": {"runs": [{"text": "Folge "}, {"text": "2"}]},
            "lengthText": {"simpleText": "١:٢٣"}
          }
        }]
      };</script>
    ''';

    final lessons = YoutubePlaylistParser.parse(html);

    expect(lessons.single.title, 'Folge 2');
    expect(lessons.single.durationSeconds, 83);
  });

  test('rejects a page without playlist data or videos', () {
    expect(
      () => YoutubePlaylistParser.parse('<html>not a playlist</html>'),
      throwsFormatException,
    );
    expect(
      () => YoutubePlaylistParser.parse(
        'var ytInitialData = {"contents":[]};</script>',
      ),
      throwsFormatException,
    );
  });
}
