import 'package:hive/hive.dart';

/// Reads and writes the app settings.
class SettingsStore {
  SettingsStore(this._box);

  static const String demoModeKey = 'demoMode';
  static const String onboardingDoneKey = 'onboardingDone';

  final Box<dynamic> _box;

  /// True when the demo trip length is used.
  bool get demoMode => _box.get(demoModeKey) == true;

  Future<void> setDemoMode(bool v) async {
    await _box.put(demoModeKey, v);
  }

  /// True when onboarding was finished.
  bool get onboardingDone => _box.get(onboardingDoneKey) == true;

  Future<void> setOnboardingDone(bool v) async {
    await _box.put(onboardingDoneKey, v);
  }
}
