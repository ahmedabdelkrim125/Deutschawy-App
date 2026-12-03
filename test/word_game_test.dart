import 'dart:convert';
import 'dart:io';

import 'package:deutschawy/feat/wordgame/data/models/word_card.dart';
import 'package:deutschawy/feat/wordgame/data/models/word_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('word bank asset is valid and ids are unique', () {
    final raw = File('assets/words/a1_words.json').readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final words = [
      for (final item in decoded['words'] as List)
        WordCard.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
    expect(words.length, greaterThan(1000));
    expect(words.map((word) => word.id).toSet().length, words.length);
    for (final word in words) {
      expect(word.german.trim(), isNotEmpty);
      expect(word.arabic.trim(), isNotEmpty);
    }
  });

  test('article detection splits noun and article', () {
    const noun = WordCard(
      id: 'x_001',
      german: 'der Tisch',
      arabic: 'الطاولة',
      category: 'home',
    );
    const verb = WordCard(
      id: 'x_002',
      german: 'gehen',
      arabic: 'يذهب',
      category: 'verbs',
    );
    expect(noun.article, 'der');
    expect(noun.bare, 'Tisch');
    expect(noun.isNoun, isTrue);
    expect(verb.article, isNull);
    expect(verb.bare, 'gehen');
  });

  test('leitner box moves up on success and falls back on failure', () {
    final now = DateTime(2026, 12, 3, 10);
    var progress = WordProgress(wordId: 'x_001', updatedAt: now);
    expect(progress.isFresh, isTrue);

    progress = progress.answered(right: true, now: now);
    expect(progress.box, 1);
    expect(progress.dueAt, now.add(const Duration(days: 1)));
    expect(progress.isDue(now), isFalse);
    expect(progress.isDue(now.add(const Duration(days: 2))), isTrue);

    for (var i = 0; i < 6; i++) {
      progress = progress.answered(right: true, now: now);
    }
    expect(progress.box, WordProgress.maxBox);
    expect(progress.isMastered, isTrue);
    expect(progress.masteredAt, isNotNull);

    progress = progress.answered(right: false, now: now);
    expect(progress.box, 3);
  });
}
