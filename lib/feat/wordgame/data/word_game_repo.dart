import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_service.dart';
import 'models/word_progress.dart';

class WordGameRepo {
  static const String _progressKey = 'word_game_progress_v1';
  static const String _pendingKey = 'word_game_pending_v1';
  static const String _table = 'word_game_progress';
  static const int _pageSize = 500;
  static const int _pushChunk = 200;

  String get _scopedProgressKey =>
      SupabaseService.instance.scopedStorageKey(_progressKey);

  String get _scopedPendingKey =>
      SupabaseService.instance.scopedStorageKey(_pendingKey);

  Future<Map<String, WordProgress>> loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    return _decode(prefs.getString(_scopedProgressKey));
  }

  Future<Map<String, WordProgress>?> syncRemote(
    Map<String, WordProgress> local,
  ) async {
    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final remote = await _fetchRemote(client, userId);
      final merged = <String, WordProgress>{...remote};
      for (final entry in local.entries) {
        final other = merged[entry.key];
        if (other == null || entry.value.updatedAt.isAfter(other.updatedAt)) {
          merged[entry.key] = entry.value;
        }
      }
      await _saveLocal(prefs, merged);

      final toPush = <String>{
        ...?prefs.getStringList(_scopedPendingKey),
        for (final entry in merged.entries)
          if (remote[entry.key] == null ||
              entry.value.updatedAt.isAfter(remote[entry.key]!.updatedAt))
            entry.key,
      };
      if (toPush.isNotEmpty) {
        await _push(client, userId, [
          for (final id in toPush)
            if (merged[id] != null) merged[id]!,
        ]);
        await prefs.remove(_scopedPendingKey);
      }
      return merged;
    } catch (error) {
      debugPrint('WordGameRepo sync failed, keeping local progress: $error');
      return null;
    }
  }

  Future<void> save(
    Map<String, WordProgress> all,
    Set<String> changedIds,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await _saveLocal(prefs, all);
    final pending = <String>{
      ...?prefs.getStringList(_scopedPendingKey),
      ...changedIds,
    };
    await prefs.setStringList(_scopedPendingKey, pending.toList());

    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) return;
    try {
      await _push(client, userId, [
        for (final id in pending)
          if (all[id] != null) all[id]!,
      ]);
      await prefs.remove(_scopedPendingKey);
    } catch (error) {
      debugPrint('WordGameRepo push queued for retry: $error');
    }
  }

  Future<Map<String, WordProgress>> _fetchRemote(
    SupabaseClient client,
    String userId,
  ) async {
    final result = <String, WordProgress>{};
    var from = 0;
    while (true) {
      final rows = await client
          .from(_table)
          .select()
          .eq('user_id', userId)
          .order('word_id')
          .range(from, from + _pageSize - 1)
          .timeout(const Duration(seconds: 12));
      for (final row in rows) {
        final progress = WordProgress.fromRow(row);
        result[progress.wordId] = progress;
      }
      if (rows.length < _pageSize) break;
      from += _pageSize;
    }
    return result;
  }

  Future<void> _push(
    SupabaseClient client,
    String userId,
    List<WordProgress> items,
  ) async {
    for (var i = 0; i < items.length; i += _pushChunk) {
      final chunk = items.sublist(
        i,
        i + _pushChunk > items.length ? items.length : i + _pushChunk,
      );
      await client
          .from(_table)
          .upsert([for (final item in chunk) item.toRow(userId)],
              onConflict: 'user_id,word_id')
          .timeout(const Duration(seconds: 12));
    }
  }

  Map<String, WordProgress> _decode(String? raw) {
    if (raw == null) return {};
    try {
      final list = jsonDecode(raw) as List;
      return {
        for (final item in list)
          (item as Map)['id'] as String: WordProgress.fromJson(
            Map<String, dynamic>.from(item),
          ),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveLocal(
    SharedPreferences prefs,
    Map<String, WordProgress> all,
  ) {
    return prefs.setString(
      _scopedProgressKey,
      jsonEncode([for (final item in all.values) item.toJson()]),
    );
  }
}
