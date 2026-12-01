import 'dart:convert';

import 'package:deutschawy/feat/vocabulary/data/models/vocab_entry.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/vocab_repo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('saves vocabulary entries locally', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = VocabRepo(
      client: MockClient((_) async => http.Response('', 500)),
    );
    final entry = VocabEntry(
      id: 'entry-1',
      text: 'Guten Morgen',
      level: 'A1',
      kind: VocabularyKind.dailyPhrase,
      sourceLanguage: VocabularyLanguage.german,
      translations: const {'ar': 'صباح الخير'},
      reminderEveryDays: 3,
      nextReminderAt: DateTime(2026, 12, 4),
      createdAt: DateTime(2026, 12, 1),
    );

    await repo.save([entry]);

    final loaded = await repo.load();
    expect(loaded.single.text, entry.text);
    expect(loaded.single.translations, entry.translations);
    expect(loaded.single.reminderEveryDays, 3);
    repo.close();
  });

  test('caches translations after the first request', () async {
    SharedPreferences.setMockInitialValues({});
    var requests = 0;
    final repo = VocabRepo(
      client: MockClient((request) async {
        requests++;
        expect(request.url.queryParameters['langpair'], 'de|ar');
        return http.Response(
          jsonEncode({
            'responseData': {'translatedText': 'صباح الخير'},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    expect(
      await repo.translate(
        text: 'Guten Morgen',
        from: VocabularyLanguage.german,
        to: VocabularyLanguage.arabic,
      ),
      'صباح الخير',
    );
    await repo.translate(
      text: 'Guten Morgen',
      from: VocabularyLanguage.german,
      to: VocabularyLanguage.arabic,
    );

    expect(requests, 1);
    repo.close();
  });

  test('extracts human audio filenames from Wiktionary templates', () {
    final repo = VocabRepo(
      client: MockClient((_) async => http.Response('', 500)),
    );

    expect(
      repo.audioFilenameFromWikitext('{{Audio|de|De-Haus.ogg}}'),
      'De-Haus.ogg',
    );
    expect(
      repo.audioFilenameFromWikitext('{{audio|Beispiel.mp3}}'),
      'Beispiel.mp3',
    );
    repo.close();
  });

  test('downloads and caches human audio bytes with their MIME type', () async {
    SharedPreferences.setMockInitialValues({});
    var requests = 0;
    final audioBytes = [79, 103, 103, 83];
    final repo = VocabRepo(
      client: MockClient((request) async {
        requests++;
        if (request.url.host == 'de.wiktionary.org') {
          return http.Response(
            jsonEncode({
              'query': {
                'pages': {
                  '1': {
                    'revisions': [
                      {
                        'slots': {
                          'main': {'content': '{{Audio|de|De-Hallo.ogg}}'},
                        },
                      },
                    ],
                  },
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.host == 'commons.wikimedia.org') {
          expect(request.url.queryParameters['titles'], 'File:De-Hallo.ogg');
          return http.Response(
            jsonEncode({
              'query': {
                'pages': {
                  '1': {
                    'imageinfo': [
                      {'url': 'https://upload.wikimedia.org/audio.ogg'},
                    ],
                  },
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.host == 'upload.wikimedia.org') {
          return http.Response.bytes(
            audioBytes,
            200,
            headers: {'content-type': 'audio/ogg'},
          );
        }
        throw StateError('Unexpected request: ${request.url}');
      }),
    );

    final audio = await repo.findHumanAudio('Hallo');
    final cachedAudio = await repo.findHumanAudio('Hallo');

    expect(audio, isNotNull);
    expect(audio!.bytes, audioBytes);
    expect(audio.mimeType, 'audio/ogg');
    expect(cachedAudio!.bytes, audioBytes);
    expect(requests, 3);
    repo.close();
  });

  test('reports network failures while looking up human audio', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = VocabRepo(
      client: MockClient((_) async {
        throw http.ClientException('Network unreachable');
      }),
    );

    await expectLater(
      repo.findHumanAudio('Hallo'),
      throwsA(isA<AudioNetworkException>()),
    );
    repo.close();
  });

  test('finds exact Commons audio when Wiktionary has no phrase entry', () async {
    SharedPreferences.setMockInitialValues({});
    var requests = 0;
    final repo = VocabRepo(
      client: MockClient((request) async {
        requests++;
        if (request.url.host == 'de.wiktionary.org' ||
            request.url.host == 'en.wiktionary.org') {
          return http.Response(
            jsonEncode({
              'query': {
                'pages': {
                  '-1': {'missing': ''},
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.host == 'commons.wikimedia.org') {
          expect(
            request.url.queryParameters['gsrsearch'],
            'intitle:"Guten Morgen" filetype:audio',
          );
          return http.Response(
            jsonEncode({
              'query': {
                'pages': {
                  '1': {
                    'title': 'File:LL-Q188 (deu)-Natschoba-guten Morgen.wav',
                    'imageinfo': [
                      {
                        'url':
                            'https://upload.wikimedia.org/audio/guten-morgen.wav',
                      },
                    ],
                  },
                  '2': {
                    'title': 'File:De-Guten Morgen.oga',
                    'imageinfo': [
                      {
                        'url':
                            'https://upload.wikimedia.org/audio/de-guten-morgen.oga',
                      },
                    ],
                  },
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.host == 'upload.wikimedia.org') {
          expect(request.url.path, '/audio/de-guten-morgen.oga');
          return http.Response.bytes(
            [79, 103, 103, 83],
            200,
            headers: {'content-type': 'audio/ogg'},
          );
        }
        throw StateError('Unexpected request: ${request.url}');
      }),
    );

    final audio = await repo.findHumanAudio('Guten Morgen');

    expect(audio, isNotNull);
    expect(audio!.bytes, [79, 103, 103, 83]);
    expect(requests, 4);
    repo.close();
  });
}
