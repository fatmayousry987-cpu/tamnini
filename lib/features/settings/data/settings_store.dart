import 'package:hive/hive.dart';

import '../../../core/config/app_config.dart';

/// Reads and writes the app settings.
class SettingsStore {
  SettingsStore(this._box);

  static const String demoModeKey = 'demoMode';
  static const String onboardingDoneKey = 'onboardingDone';
  static const String tripMinutesKey = 'tripMinutes';
  static const String nameKey = 'name';

  final Box<dynamic> _box;

  /// True when the demo trip length is used.
  bool get demoMode => _box.get(demoModeKey) == true;

  Future<void> setDemoMode(bool v) async {
    await _box.put(demoModeKey, v);
  }

  /// Trip length in minutes chosen on the start screen.
  int get tripMinutes {
    final value = _box.get(tripMinutesKey);
    if (value is int && value > 0) return value;
    return AppConfig.defaultTripMinutes;
  }

  Future<void> setTripMinutes(int minutes) async {
    await _box.put(tripMinutesKey, minutes);
  }

  /// The name she typed. Empty when she did not type one.
  String get userName {
    final value = _box.get(nameKey);
    if (value is String) return value.trim();
    return '';
  }

  Future<void> setUserName(String name) async {
    await _box.put(nameKey, name.trim());
  }

  /// True when onboarding was finished.
  bool get onboardingDone => _box.get(onboardingDoneKey) == true;

  Future<void> setOnboardingDone(bool v) async {
    await _box.put(onboardingDoneKey, v);
  }
}
