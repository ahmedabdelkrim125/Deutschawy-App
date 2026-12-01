import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/vocab_entry.dart';

class VocabRepo {
  VocabRepo({http.Client? client}) : _client = client ?? http.Client();

  static const _entriesKey = 'vocabulary_entries_v1';
  static const _translationCacheKey = 'vocabulary_translation_cache_v1';
  static const _audioCacheKey = 'vocabulary_audio_cache_v1';
  static const _missingAudioMarker = '__no_recording__';
  static const _timeout = Duration(seconds: 15);

  final http.Client _client;

  Future<List<VocabEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_entriesKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List;
    return [
      for (final entry in decoded)
        VocabEntry.fromJson(Map<String, dynamic>.from(entry as Map)),
    ];
  }

  Future<void> save(List<VocabEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _entriesKey,
      jsonEncode([for (final entry in entries) entry.toJson()]),
    );
  }

  Future<String> translate({
    required String text,
    required VocabularyLanguage from,
    required VocabularyLanguage to,
  }) async {
    if (from == to) return text;
    final prefs = await SharedPreferences.getInstance();
    final cache = _decodeStringMap(prefs.getString(_translationCacheKey));
    final key = '${from.code}:${to.code}:$text';
    final cached = cache[key];
    if (cached != null) return cached;

    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': text,
      'langpair': '${from.code}|${to.code}',
    });
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw VocabException(
        'Translation service returned ${response.statusCode}',
      );
    }

    final json = jsonDecode(utf8.decode(response.bodyBytes));
    final result = json is Map<String, dynamic> ? json['responseData'] : null;
    final translated = result is Map<String, dynamic>
        ? result['translatedText']?.toString().trim()
        : null;
    if (translated == null || translated.isEmpty) {
      throw const VocabException('No translation was returned');
    }

    final decoded = _decodeHtmlEntities(translated);
    cache[key] = decoded;
    await prefs.setString(_translationCacheKey, jsonEncode(cache));
    return decoded;
  }

  Future<String?> findHumanAudio(String text) async {
    final normalized = text.trim();
    if (normalized.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final cache = _decodeStringMap(prefs.getString(_audioCacheKey));
    final cached = cache[normalized.toLowerCase()];
    if (cached == _missingAudioMarker) return null;
    if (cached != null) return cached;

    final filename = await _findWiktionaryFilename(
      'de.wiktionary.org',
      normalized,
    );
    final selectedFilename =
        filename ??
        await _findWiktionaryFilename('en.wiktionary.org', normalized);
    if (selectedFilename == null) {
      cache[normalized.toLowerCase()] = _missingAudioMarker;
      await prefs.setString(_audioCacheKey, jsonEncode(cache));
      return null;
    }

    final fileUri = Uri.https('commons.wikimedia.org', '/w/api.php', {
      'action': 'query',
      'titles': 'File:$selectedFilename',
      'prop': 'imageinfo',
      'iiprop': 'url',
      'format': 'json',
    });
    final fileResponse = await _client
        .get(fileUri, headers: _wiktionaryHeaders)
        .timeout(_timeout);
    if (fileResponse.statusCode != 200) {
      throw VocabException(
        'Wikimedia audio returned ${fileResponse.statusCode}',
      );
    }

    final fileJson = jsonDecode(utf8.decode(fileResponse.bodyBytes));
    final query = fileJson is Map<dynamic, dynamic> ? fileJson['query'] : null;
    final pages = query is Map<dynamic, dynamic> ? query['pages'] : null;
    Map<dynamic, dynamic>? page;
    if (pages is Map<dynamic, dynamic>) {
      final matches = pages.values.whereType<Map<dynamic, dynamic>>();
      if (matches.isNotEmpty) page = matches.first;
    }
    final imageInfo = page == null ? null : page['imageinfo'];
    String? url;
    if (imageInfo is List && imageInfo.isNotEmpty) {
      final first = imageInfo.first;
      if (first is Map<dynamic, dynamic>) url = first['url']?.toString();
    }
    if (url == null || Uri.tryParse(url)?.hasAbsolutePath != true) {
      cache[normalized.toLowerCase()] = _missingAudioMarker;
      await prefs.setString(_audioCacheKey, jsonEncode(cache));
      return null;
    }

    cache[normalized.toLowerCase()] = url;
    await prefs.setString(_audioCacheKey, jsonEncode(cache));
    return url;
  }

  Future<String?> _findWiktionaryFilename(String host, String word) async {
    final uri = Uri.https(host, '/w/api.php', {
      'action': 'query',
      'titles': word,
      'prop': 'revisions',
      'rvprop': 'content',
      'rvslots': 'main',
      'format': 'json',
    });
    final response = await _client
        .get(uri, headers: _wiktionaryHeaders)
        .timeout(_timeout);
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw VocabException('Wiktionary returned ${response.statusCode}');
    }

    final json = jsonDecode(utf8.decode(response.bodyBytes));
    final query = json is Map<dynamic, dynamic> ? json['query'] : null;
    final pages = query is Map<dynamic, dynamic> ? query['pages'] : null;
    Map<dynamic, dynamic>? page;
    if (pages is Map<dynamic, dynamic>) {
      final matches = pages.values.whereType<Map<dynamic, dynamic>>();
      if (matches.isNotEmpty) page = matches.first;
    }
    final revisions = page == null ? null : page['revisions'];
    if (revisions is! List || revisions.isEmpty) return null;
    final revision = revisions.first as Map<dynamic, dynamic>;
    final slots = revision['slots'];
    final main = slots is Map<dynamic, dynamic> ? slots['main'] : null;
    final content = main is Map<dynamic, dynamic>
        ? (main['content'] ?? main['*'])?.toString()
        : (revision['content'] ?? revision['*'])?.toString();
    if (content == null) return null;

    final audioTemplate = RegExp(
      r'\{\{\s*audio\s*\|\s*(?:de\s*\|\s*)?([^|}\n]+?\.(?:ogg|oga|mp3|wav))',
      caseSensitive: false,
    );
    final fileLink = RegExp(
      r'\[\[(?:Datei|File):\s*([^|\]]+\.(?:ogg|oga|mp3|wav))',
      caseSensitive: false,
    );
    final match =
        audioTemplate.firstMatch(content) ?? fileLink.firstMatch(content);
    return match?.group(1)?.trim().replaceAll('_', ' ');
  }

  Map<String, String> _decodeStringMap(String? raw) {
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<dynamic, dynamic>) return {};
    return {
      for (final entry in decoded.entries)
        if (entry.key is String && entry.value is String)
          entry.key as String: entry.value as String,
    };
  }

  String _decodeHtmlEntities(String text) {
    const entities = {
      '&amp;': '&',
      '&quot;': '"',
      '&#39;': "'",
      '&lt;': '<',
      '&gt;': '>',
    };
    var result = text;
    for (final entry in entities.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result;
  }

  static const _wiktionaryHeaders = {
    'Accept': 'application/json',
    'User-Agent': 'Deutschawy/1.0 (language-learning app)',
  };

  @visibleForTesting
  String? audioFilenameFromWikitext(String content) {
    final match = RegExp(
      r'\{\{\s*audio\s*\|\s*(?:de\s*\|\s*)?([^|}\n]+?\.(?:ogg|oga|mp3|wav))',
      caseSensitive: false,
    ).firstMatch(content);
    return match?.group(1)?.trim();
  }

  void close() => _client.close();
}

class VocabException implements Exception {
  const VocabException(this.message);

  final String message;

  @override
  String toString() => message;
}
