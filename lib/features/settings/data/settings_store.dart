import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../../core/config/app_config.dart';

/// Reads and writes the app settings.
///
/// It is a [ChangeNotifier] only for the theme: the app listens to it, so a
/// new theme shows at once, with no restart.
class SettingsStore extends ChangeNotifier {
  SettingsStore(this._box);

  static const String demoModeKey = 'demoMode';
  static const String onboardingDoneKey = 'onboardingDone';
  static const String tripMinutesKey = 'tripMinutes';
  static const String nameKey = 'name';
  static const String fakeCallNameKey = 'fakeCallName';
  static const String fakeCallSoundKey = 'fakeCallSound';
  static const String themeModeKey = 'themeMode';

  /// The three looks: light, dark, and the phone's own setting.
  static const String themeLight = 'light';
  static const String themeDark = 'dark';
  static const String themeSystem = 'system';

  /// The caller name when she never changed it.
  static const String defaultFakeCallName = 'ماما';

  /// The longest caller name the sheet accepts.
  static const int fakeCallNameMaxLength = 20;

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

  /// The caller name of the simulated call. Never empty.
  String get fakeCallName {
    final value = _box.get(fakeCallNameKey);
    if (value is! String) return defaultFakeCallName;
    final name = value.trim();
    if (name.isEmpty) return defaultFakeCallName;
    if (name.length > fakeCallNameMaxLength) {
      return name.substring(0, fakeCallNameMaxLength);
    }
    return name;
  }

  Future<void> setFakeCallName(String name) async {
    var safe = name.trim();
    if (safe.isEmpty) safe = defaultFakeCallName;
    if (safe.length > fakeCallNameMaxLength) {
      safe = safe.substring(0, fakeCallNameMaxLength);
    }
    await _box.put(fakeCallNameKey, safe);
  }

  /// True when the simulated call rings and vibrates.
  bool get fakeCallSound {
    final value = _box.get(fakeCallSoundKey);
    return value is bool ? value : true;
  }

  Future<void> setFakeCallSound(bool value) async {
    await _box.put(fakeCallSoundKey, value);
  }

  /// The chosen look. Anything unknown falls back to the light theme.
  String get themeMode {
    final value = _box.get(themeModeKey);
    if (value == themeDark || value == themeSystem) return value as String;
    return themeLight;
  }

  /// Saves the look and tells the app, so it changes at once.
  Future<void> setThemeMode(String mode) async {
    final safe = mode == themeDark || mode == themeSystem ? mode : themeLight;
    await _box.put(themeModeKey, safe);
    notifyListeners();
  }

  /// True when onboarding was finished.
  bool get onboardingDone => _box.get(onboardingDoneKey) == true;

  Future<void> setOnboardingDone(bool v) async {
    await _box.put(onboardingDoneKey, v);
  }
}
