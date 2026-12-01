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
}
