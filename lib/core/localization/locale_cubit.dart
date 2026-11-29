import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  }
}
