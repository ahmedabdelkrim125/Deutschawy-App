import 'dart:convert';

import 'package:flutter/services.dart';

import 'models/word_card.dart';

class WordBank {
  WordBank._();

  static final WordBank instance = WordBank._();

  static const String _asset = 'assets/words/a1_words.json';

  List<WordCard>? _cache;

  Future<List<WordCard>> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(_asset);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = decoded['words'] as List;
    final words = [
      for (final item in list)
        WordCard.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
    _cache = words;
    return words;
  }
}
