import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_service.dart';
import '../models/vocab_entry.dart';

class VocabRepo {
  VocabRepo({http.Client? client}) : _client = client ?? http.Client();

  static const _entriesKey = 'vocabulary_entries_v1';
  static const _dirtyIdsKey = 'vocabulary_dirty_ids_v1';
  static const _deletedIdsKey = 'vocabulary_deleted_ids_v1';
  static const _translationCacheKey = 'vocabulary_translation_cache_v1';
  static const _audioCacheKey = 'vocabulary_audio_cache_v1';
  static const _timeout = Duration(seconds: 15);

  final http.Client _client;
  final Map<String, HumanAudio> _audioBytesCache = {};

  String get _scopedEntriesKey =>
      SupabaseService.instance.scopedStorageKey(_entriesKey);

  String get _scopedDirtyKey =>
      SupabaseService.instance.scopedStorageKey(_dirtyIdsKey);

  String get _scopedDeletedKey =>
      SupabaseService.instance.scopedStorageKey(_deletedIdsKey);

  Future<List<VocabEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    var local = _decodeEntries(prefs.getString(_scopedEntriesKey));
    final dirtyIds = Set<String>.from(
      prefs.getStringList(_scopedDirtyKey) ?? const [],
    );
    final deletedIds = Set<String>.from(
      prefs.getStringList(_scopedDeletedKey) ?? const [],
    );

    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;

    // Migrate any pre-login unscoped local entries into the authenticated scope.
    if (userId != null && _scopedEntriesKey != _entriesKey) {
      final legacy = _decodeEntries(prefs.getString(_entriesKey));
      if (legacy.isNotEmpty) {
        final byId = {for (final e in local) e.id: e};
        for (final item in legacy) {
          if (!deletedIds.contains(item.id) && !byId.containsKey(item.id)) {
            byId[item.id] = item;
            dirtyIds.add(item.id);
          }
        }
        local = byId.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        await _saveLocal(prefs, local);
        await prefs.setStringList(_scopedDirtyKey, dirtyIds.toList());
        await prefs.remove(_entriesKey);
      }
    }

    if (client == null || userId == null) return local;

    try {
      if (deletedIds.isNotEmpty) {
        await client
            .from('vocab_entries')
            .delete()
            .eq('user_id', userId)
            .inFilter('client_entry_id', deletedIds.toList())
            .timeout(const Duration(seconds: 10));
        deletedIds.clear();
        await prefs.setStringList(_scopedDeletedKey, const []);
      }

      final rows = await client
          .from('vocab_entries')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 10));

      final remote = <VocabEntry>[];
      for (final row in rows) {
        final parsed = _tryFromRow(Map<String, dynamic>.from(row as Map));
        if (parsed != null && !deletedIds.contains(parsed.id)) {
          remote.add(parsed);
        }
      }

      final remoteById = {for (final entry in remote) entry.id: entry};
      final mergedById = <String, VocabEntry>{...remoteById};
      final toPush = <VocabEntry>[];

      for (final entry in local) {
        if (deletedIds.contains(entry.id)) continue;
        final remoteEntry = remoteById[entry.id];
        if (remoteEntry == null) {
          // Local entry was not yet synced (e.g. added offline or prior error): keep & push it.
          mergedById[entry.id] = entry;
          toPush.add(entry);
        } else if (dirtyIds.contains(entry.id)) {
          mergedById[entry.id] = entry;
          toPush.add(entry);
        }
      }

      if (toPush.isNotEmpty) {
        await _upsertRows(client, userId, toPush);
        dirtyIds.removeAll([for (final e in toPush) e.id]);
        await prefs.setStringList(_scopedDirtyKey, dirtyIds.toList());
      }

      final merged = mergedById.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      await _saveLocal(prefs, merged);
      return merged;
    } catch (error) {
      debugPrint('VocabRepo Supabase load fallback to local cache: $error');
      return local;
    }
  }

  Future<void> save(List<VocabEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await _saveLocal(prefs, entries);

    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) return;
    try {
      await _upsertRows(client, userId, entries);
      await prefs.setStringList(_scopedDirtyKey, const []);
    } catch (error) {
      final dirty = <String>{
        ...(prefs.getStringList(_scopedDirtyKey) ?? const []),
        for (final entry in entries) entry.id,
      };
      await prefs.setStringList(_scopedDirtyKey, dirty.toList());
      debugPrint('VocabRepo Supabase save warning (queued locally): $error');
    }
  }

  Future<void> upsertEntry(
    VocabEntry entry,
    List<VocabEntry> allEntries,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await _saveLocal(prefs, allEntries);

    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) {
      final dirty = <String>{
        ...(prefs.getStringList(_scopedDirtyKey) ?? const []),
        entry.id,
      };
      await prefs.setStringList(_scopedDirtyKey, dirty.toList());
      return;
    }

    try {
      await _upsertRows(client, userId, [entry]);
      final dirty = Set<String>.from(
        prefs.getStringList(_scopedDirtyKey) ?? const [],
      )..remove(entry.id);
      await prefs.setStringList(_scopedDirtyKey, dirty.toList());
    } catch (error) {
      final dirty = <String>{
        ...(prefs.getStringList(_scopedDirtyKey) ?? const []),
        entry.id,
      };
      await prefs.setStringList(_scopedDirtyKey, dirty.toList());
      debugPrint('VocabRepo Supabase upsert warning (queued locally): $error');
    }
  }

  Future<void> deleteEntry(
    String entryId,
    List<VocabEntry> remainingEntries,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await _saveLocal(prefs, remainingEntries);
    final dirty = Set<String>.from(
      prefs.getStringList(_scopedDirtyKey) ?? const [],
    )..remove(entryId);
    await prefs.setStringList(_scopedDirtyKey, dirty.toList());

    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) {
      final deleted = <String>{
        ...(prefs.getStringList(_scopedDeletedKey) ?? const []),
        entryId,
      };
      await prefs.setStringList(_scopedDeletedKey, deleted.toList());
      return;
    }

    try {
      await client
          .from('vocab_entries')
          .delete()
          .eq('user_id', userId)
          .eq('client_entry_id', entryId)
          .timeout(const Duration(seconds: 10));
    } catch (error) {
      final deleted = <String>{
        ...(prefs.getStringList(_scopedDeletedKey) ?? const []),
        entryId,
      };
      await prefs.setStringList(_scopedDeletedKey, deleted.toList());
      debugPrint('VocabRepo Supabase delete warning (queued locally): $error');
    }
  }

  List<VocabEntry> _decodeEntries(String? raw) {
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw) as List;
      return [
        for (final entry in decoded)
          VocabEntry.fromJson(Map<String, dynamic>.from(entry as Map)),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveLocal(SharedPreferences prefs, List<VocabEntry> entries) {
    return prefs.setString(
      _scopedEntriesKey,
      jsonEncode([for (final entry in entries) entry.toJson()]),
    );
  }

  Future<void> _upsertRows(
    SupabaseClient client,
    String userId,
    List<VocabEntry> entries,
  ) async {
    if (entries.isEmpty) return;
    final rows = [
      for (final entry in entries)
        {
          'user_id': userId,
          'client_entry_id': entry.id,
          'text': entry.text,
          'level': entry.level,
          'kind': entry.kind.name,
          'source_language': entry.sourceLanguage.code,
          'translations': entry.translations,
          'reminder_every_minutes': entry.reminderEveryMinutes,
          'next_reminder_at': entry.nextReminderAt?.toUtc().toIso8601String(),
          'srs_repetitions': entry.srsRepetitions,
          'srs_interval_minutes': entry.srsIntervalMinutes,
          'srs_ease_factor': entry.srsEaseFactor,
          'srs_lapses': entry.srsLapses,
          'correct_streak': entry.correctStreak,
          'next_review_at': entry.nextReviewAt?.toUtc().toIso8601String(),
          'last_reviewed_at': entry.lastReviewedAt?.toUtc().toIso8601String(),
          'created_at': entry.createdAt.toUtc().toIso8601String(),
        },
    ];
    await client
        .from('vocab_entries')
        .upsert(rows, onConflict: 'user_id,client_entry_id')
        .timeout(const Duration(seconds: 12));
  }

  VocabEntry? _tryFromRow(Map<String, dynamic> row) {
    try {
      final id = row['client_entry_id']?.toString() ?? '';
      final text = row['text']?.toString() ?? '';
      if (id.isEmpty || text.isEmpty) return null;

      final kindRaw = (row['kind']?.toString() ?? 'word').toLowerCase();
      final kind = kindRaw == 'dailyphrase' || kindRaw == 'daily_phrase'
          ? VocabularyKind.dailyPhrase
          : VocabularyKind.word;

      final langCode = (row['source_language']?.toString() ?? 'de')
          .toLowerCase();
      final sourceLanguage = VocabularyLanguage.values.firstWhere(
        (l) => l.code == langCode,
        orElse: () => VocabularyLanguage.german,
      );

      final rawTranslations = row['translations'];
      Map<String, String> translations = const {};
      if (rawTranslations is Map) {
        translations = {
          for (final entry in rawTranslations.entries)
            if (entry.value != null)
              entry.key.toString(): entry.value.toString(),
        };
      } else if (rawTranslations is String && rawTranslations.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawTranslations);
          if (decoded is Map) {
            translations = {
              for (final entry in decoded.entries)
                if (entry.value != null)
                  entry.key.toString(): entry.value.toString(),
            };
          }
        } catch (_) {}
      }

      return VocabEntry(
        id: id,
        text: text,
        level: row['level']?.toString() ?? 'A1',
        kind: kind,
        sourceLanguage: sourceLanguage,
        translations: translations,
        reminderEveryMinutes:
            (row['reminder_every_minutes'] as num?)?.toInt() ?? 0,
        nextReminderAt: DateTime.tryParse(
          row['next_reminder_at']?.toString() ?? '',
        )?.toLocal(),
        createdAt:
            DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
            DateTime.fromMillisecondsSinceEpoch(0),
        srsRepetitions: (row['srs_repetitions'] as num?)?.toInt() ?? 0,
        srsIntervalMinutes: (row['srs_interval_minutes'] as num?)?.toInt() ?? 0,
        srsEaseFactor: (row['srs_ease_factor'] as num?)?.toDouble() ?? 2.5,
        srsLapses: (row['srs_lapses'] as num?)?.toInt() ?? 0,
        correctStreak: (row['correct_streak'] as num?)?.toInt() ?? 0,
        nextReviewAt: DateTime.tryParse(
          row['next_review_at']?.toString() ?? '',
        )?.toLocal(),
        lastReviewedAt: DateTime.tryParse(
          row['last_reviewed_at']?.toString() ?? '',
        )?.toLocal(),
      );
    } catch (_) {
      return null;
    }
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

  Future<HumanAudio?> findHumanAudio(String text) async {
    final normalized = text.trim();
    if (normalized.isEmpty) return null;
    final cacheKey = normalized.toLowerCase();
    final cachedBytes = _audioBytesCache[cacheKey];
    if (cachedBytes != null) return cachedBytes;

    final url = await _findHumanAudioUrl(normalized);
    if (url == null) return null;

    final response = await _audioGet(Uri.parse(url));
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw VocabException('Audio file returned ${response.statusCode}');
    }
    if (response.bodyBytes.isEmpty) {
      throw const VocabException('Audio file was empty');
    }

    final contentType = response.headers['content-type']
        ?.split(';')
        .first
        .trim();
    final audio = HumanAudio(
      bytes: Uint8List.fromList(response.bodyBytes),
      mimeType: contentType?.startsWith('audio/') == true
          ? contentType!
          : _mimeTypeFromUrl(url),
    );
    _audioBytesCache[cacheKey] = audio;
    return audio;
  }

  /// Resolves the clearest available German pronunciation audio:
  /// 1) Real native human recording from Wiktionary / Wikimedia Commons.
  /// 2) Natural cloud neural TTS MP3 audio (Google Translate German voice).
  /// Returns `null` if offline or unavailable so callers can fall back to
  /// enhanced device TTS.
  Future<HumanAudio?> fetchNaturalPronunciation(String text) async {
    final normalized = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (normalized.isEmpty) return null;

    final ttsCacheKey = 'natural:${normalized.toLowerCase()}';
    final cached = _audioBytesCache[ttsCacheKey];
    if (cached != null) return cached;

    try {
      final human = await findHumanAudio(normalized);
      if (human != null) {
        _audioBytesCache[ttsCacheKey] = human;
        return human;
      }
    } catch (_) {
      // Fall through to natural cloud TTS if Wiktionary/Commons lookup fails.
    }

    final chunks = _splitTtsChunks(normalized, maxLength: 180);
    final combinedBytes = <int>[];
    for (final chunk in chunks) {
      final uri = Uri.https('translate.googleapis.com', '/translate_tts', {
        'ie': 'UTF-8',
        'client': 'gtx',
        'tl': 'de-DE',
        'dt': 't',
        'q': chunk,
      });
      http.Response? response;
      try {
        response = await _client
            .get(
              uri,
              headers: const {
                'Accept': 'audio/mpeg, audio/*;q=0.9',
                'User-Agent':
                    'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
              },
            )
            .timeout(_timeout);
      } catch (_) {
        response = null;
      }

      if (response == null ||
          response.statusCode != 200 ||
          response.bodyBytes.isEmpty) {
        final fallbackUri = Uri.https(
          'translate.google.com',
          '/translate_tts',
          {'ie': 'UTF-8', 'client': 'tw-ob', 'tl': 'de', 'q': chunk},
        );
        try {
          response = await _client
              .get(
                fallbackUri,
                headers: const {
                  'Accept': 'audio/mpeg, audio/*;q=0.9',
                  'User-Agent':
                      'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
                },
              )
              .timeout(_timeout);
        } catch (_) {
          return null;
        }
      }

      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return null;
      }
      final contentType = response.headers['content-type']?.toLowerCase() ?? '';
      if (contentType.contains('text/html')) {
        return null;
      }
      combinedBytes.addAll(response.bodyBytes);
    }

    if (combinedBytes.isEmpty) return null;
    final audio = HumanAudio(
      bytes: Uint8List.fromList(combinedBytes),
      mimeType: 'audio/mpeg',
    );
    _audioBytesCache[ttsCacheKey] = audio;
    return audio;
  }

  List<String> _splitTtsChunks(String text, {required int maxLength}) {
    if (text.length <= maxLength) return [text];
    final words = text.split(' ');
    final chunks = <String>[];
    final current = StringBuffer();
    for (final word in words) {
      if (current.isEmpty) {
        current.write(word);
      } else if (current.length + 1 + word.length <= maxLength) {
        current
          ..write(' ')
          ..write(word);
      } else {
        chunks.add(current.toString());
        current
          ..clear()
          ..write(word);
      }
    }
    if (current.isNotEmpty) chunks.add(current.toString());
    return chunks;
  }

  Future<String?> _findHumanAudioUrl(String normalized) async {
    final prefs = await SharedPreferences.getInstance();
    final cache = _decodeStringMap(prefs.getString(_audioCacheKey));
    final key = normalized.toLowerCase();
    final cached = cache[key];
    if (cached == '__no_recording__') {
      cache.remove(key);
      await prefs.setString(_audioCacheKey, jsonEncode(cache));
    } else if (cached != null) {
      return cached;
    }

    Future<String?> searchCommons() async {
      final url = await _findCommonsAudioUrl(normalized);
      if (url != null) {
        cache[key] = url;
        await prefs.setString(_audioCacheKey, jsonEncode(cache));
      }
      return url;
    }

    final filename = await _findWiktionaryFilename(
      'de.wiktionary.org',
      normalized,
    );
    final selectedFilename =
        filename ??
        await _findWiktionaryFilename('en.wiktionary.org', normalized);
    if (selectedFilename == null) {
      return searchCommons();
    }

    final fileUri = Uri.https('commons.wikimedia.org', '/w/api.php', {
      'action': 'query',
      'titles': 'File:$selectedFilename',
      'prop': 'imageinfo',
      'iiprop': 'url',
      'format': 'json',
    });
    final fileResponse = await _audioGet(fileUri);
    if (fileResponse.statusCode == 404) {
      return searchCommons();
    }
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
      return searchCommons();
    }

    cache[key] = url;
    await prefs.setString(_audioCacheKey, jsonEncode(cache));
    return url;
  }

  Future<String?> _findCommonsAudioUrl(String phrase) async {
    final searchPhrase = phrase.replaceAll(RegExp(r'["\r\n]'), ' ').trim();
    if (searchPhrase.isEmpty) return null;
    final uri = Uri.https('commons.wikimedia.org', '/w/api.php', {
      'action': 'query',
      'generator': 'search',
      'gsrsearch': 'intitle:"$searchPhrase" filetype:audio',
      'gsrnamespace': '6',
      'gsrlimit': '10',
      'prop': 'imageinfo',
      'iiprop': 'url',
      'format': 'json',
    });
    final response = await _audioGet(uri);
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw VocabException('Wikimedia search returned ${response.statusCode}');
    }

    final json = jsonDecode(utf8.decode(response.bodyBytes));
    final query = json is Map<dynamic, dynamic> ? json['query'] : null;
    final pages = query is Map<dynamic, dynamic> ? query['pages'] : null;
    if (pages is! Map<dynamic, dynamic>) return null;
    final normalizedPhrase = _normalizeAudioTitle(searchPhrase);
    final matchingPages = pages.values.whereType<Map<dynamic, dynamic>>().where(
      (page) {
        final title = page['title']?.toString() ?? '';
        final normalizedTitle = _normalizeAudioTitle(title);
        return ' $normalizedTitle '.contains(' $normalizedPhrase ');
      },
    ).toList();
    if (matchingPages.isEmpty) return null;

    matchingPages.sort((first, second) {
      final firstGerman = _hasGermanAudioPrefix(first['title']?.toString());
      final secondGerman = _hasGermanAudioPrefix(second['title']?.toString());
      if (firstGerman == secondGerman) return 0;
      return firstGerman ? -1 : 1;
    });
    for (final page in matchingPages) {
      final imageInfo = page['imageinfo'];
      if (imageInfo is List && imageInfo.isNotEmpty) {
        final first = imageInfo.first;
        final url = first is Map<dynamic, dynamic>
            ? first['url']?.toString()
            : null;
        if (url != null && Uri.tryParse(url)?.hasAbsolutePath == true) {
          return url;
        }
      }
    }
    return null;
  }

  String _normalizeAudioTitle(String title) {
    final withoutFilePrefix = title.replaceFirst(
      RegExp(r'^File:', caseSensitive: false),
      '',
    );
    final withoutExtension = withoutFilePrefix.replaceFirst(
      RegExp(r'\.(?:ogg|oga|mp3|wav)$', caseSensitive: false),
      '',
    );
    return withoutExtension
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9äöüß]+'), ' ')
        .trim();
  }

  bool _hasGermanAudioPrefix(String? title) =>
      title != null &&
      RegExp(r'^File:de[-_ ]', caseSensitive: false).hasMatch(title);

  Future<String?> _findWiktionaryFilename(String host, String word) async {
    final uri = Uri.https(host, '/w/api.php', {
      'action': 'query',
      'titles': word,
      'prop': 'revisions',
      'rvprop': 'content',
      'rvslots': 'main',
      'format': 'json',
    });
    final response = await _audioGet(uri);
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

  Future<http.Response> _audioGet(Uri uri) async {
    try {
      final response = await _client
          .get(uri, headers: _wiktionaryHeaders)
          .timeout(_timeout);
      if (response.statusCode < 200 ||
          (response.statusCode >= 400 && response.statusCode != 404)) {
        throw AudioNetworkException('HTTP ${response.statusCode}');
      }
      return response;
    } on AudioNetworkException {
      rethrow;
    } on http.ClientException catch (error) {
      throw AudioNetworkException(error);
    } on TimeoutException catch (error) {
      throw AudioNetworkException(error);
    }
  }

  String _mimeTypeFromUrl(String url) {
    final extension = Uri.parse(url).path.toLowerCase().split('.').last;
    return switch (extension) {
      'mp3' => 'audio/mpeg',
      'wav' => 'audio/wav',
      _ => 'audio/ogg',
    };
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

class AudioNetworkException implements Exception {
  const AudioNetworkException(this.cause);

  final Object cause;

  @override
  String toString() => 'Audio network request failed: $cause';
}

class HumanAudio {
  const HumanAudio({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;
}
