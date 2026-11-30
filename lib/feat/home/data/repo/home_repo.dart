import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/home_data.dart';

class HomeRepo {
  static const String _key = 'home_data_v1';

  Future<HomeData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const HomeData();
    try {
      return HomeData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const HomeData();
    }
  }

  Future<void> save(HomeData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data.toJson()));
  }
}
