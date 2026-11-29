import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  const AppPrefs(this._prefs);

  static const String _onboardingKey = 'onboarding_done';

  final SharedPreferences _prefs;

  bool get onboardingDone => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> markOnboardingDone() => _prefs.setBool(_onboardingKey, true);
}
