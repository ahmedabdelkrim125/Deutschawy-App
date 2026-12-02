import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../supabase/supabase_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs) : super(_read(_prefs));

  static const String _key = 'theme_mode';

  final SharedPreferences _prefs;

  static ThemeMode _read(SharedPreferences prefs) {
    return _fromString(prefs.getString(_key));
  }

  static ThemeMode _fromString(String? value) {
    return switch (value) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  static String _toString(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
  }

  bool get isDark => state == ThemeMode.dark;

  Future<void> setMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    final value = _toString(mode);
    await _prefs.setString(_key, value);
    unawaited(_syncRemote(value));
  }

  Future<void> syncFromProfile(String? remoteMode) async {
    if (remoteMode == null || remoteMode.isEmpty) return;
    final parsed = _fromString(remoteMode);
    if (parsed == state) return;
    emit(parsed);
    await _prefs.setString(_key, _toString(parsed));
  }

  Future<void> _syncRemote(String value) async {
    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) return;
    try {
      await client.from('profiles').upsert({
        'id': userId,
        'theme_mode': value,
      });
    } catch (_) {}
  }

  Future<void> toggle() => setMode(isDark ? ThemeMode.light : ThemeMode.dark);
}
