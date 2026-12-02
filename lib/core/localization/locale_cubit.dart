import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../notifications/firebase_notification_service.dart';
import '../supabase/supabase_service.dart';
import 'app_strings.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._prefs) : super(_read(_prefs));

  static const String _key = 'language_code';

  final SharedPreferences _prefs;

  static Locale _read(SharedPreferences prefs) {
    final code = prefs.getString(_key);
    if (code != null && AppStrings.codes.contains(code)) return Locale(code);
    return const Locale('ar');
  }

  Future<void> setLanguage(String code) async {
    if (code == state.languageCode) return;
    emit(Locale(code));
    await _prefs.setString(_key, code);
    unawaited(FirebaseNotificationService.instance.syncTopicSubscriptions(code));
    unawaited(_syncRemote(code));
  }

  Future<void> syncFromProfile(String? remoteLocale) async {
    if (remoteLocale == null || !AppStrings.codes.contains(remoteLocale)) return;
    if (remoteLocale == state.languageCode) return;
    emit(Locale(remoteLocale));
    await _prefs.setString(_key, remoteLocale);
    unawaited(
      FirebaseNotificationService.instance.syncTopicSubscriptions(remoteLocale),
    );
  }

  Future<void> _syncRemote(String code) async {
    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) return;
    try {
      await client.from('profiles').upsert({
        'id': userId,
        'preferred_locale': code,
      });
    } catch (_) {}
  }
}
