import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:tamnini/core/config/app_config.dart';
import 'package:tamnini/core/storage/hive_boxes.dart';
import 'package:tamnini/features/settings/data/settings_store.dart';

void main() {
  late Directory tempDir;
  late SettingsStore settings;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('settings_store_test');
    await HiveBoxes.initForTest(tempDir.path);
    settings = SettingsStore(HiveBoxes.settingsBox);
  });

  tearDown(() async {
    await Hive.close();
    tempDir.deleteSync(recursive: true);
  });

  test('settings: trip minutes are remembered', () async {
    expect(settings.tripMinutes, AppConfig.defaultTripMinutes);

    await settings.setTripMinutes(35);

    expect(settings.tripMinutes, 35);
    expect(SettingsStore(HiveBoxes.settingsBox).tripMinutes, 35);
  });

  test('settings: a bad stored value falls back to the default', () async {
    await HiveBoxes.settingsBox.put(SettingsStore.tripMinutesKey, 'nonsense');

    expect(settings.tripMinutes, AppConfig.defaultTripMinutes);
  });

  test('settings: the name is remembered', () async {
    expect(settings.userName, '');

    await settings.setUserName('  فاطمة ');

    expect(settings.userName, 'فاطمة');
    expect(SettingsStore(HiveBoxes.settingsBox).userName, 'فاطمة');
  });

  test('settings: a bad stored name is empty', () async {
    await HiveBoxes.settingsBox.put(SettingsStore.nameKey, 42);

    expect(settings.userName, '');
  });

  test('settings: the fake call has safe defaults', () async {
    expect(settings.fakeCallName, SettingsStore.defaultFakeCallName);
    expect(settings.fakeCallSound, isTrue);
  });

  test('settings: the fake call name is trimmed and kept', () async {
    await settings.setFakeCallName('  ماما  ');

    expect(settings.fakeCallName, 'ماما');
    expect(SettingsStore(HiveBoxes.settingsBox).fakeCallName, 'ماما');
  });

  test('settings: the fake call name is at most 20 characters', () async {
    await settings.setFakeCallName('أحمد محمد علي حسن محمود سيد');

    expect(settings.fakeCallName.length, SettingsStore.fakeCallNameMaxLength);
  });

  test('settings: an empty fake call name falls back to the default', () async {
    await settings.setFakeCallName('   ');

    expect(settings.fakeCallName, SettingsStore.defaultFakeCallName);
  });

  test('settings: bad stored fake call values fall back safely', () async {
    await HiveBoxes.settingsBox.put(SettingsStore.fakeCallNameKey, 42);
    await HiveBoxes.settingsBox.put(SettingsStore.fakeCallSoundKey, 'yes');

    expect(settings.fakeCallName, SettingsStore.defaultFakeCallName);
    expect(settings.fakeCallSound, isTrue);

    await HiveBoxes.settingsBox.put(SettingsStore.fakeCallNameKey, '  ');

    expect(settings.fakeCallName, SettingsStore.defaultFakeCallName);
  });

  test('settings: the look is light until she changes it', () async {
    expect(settings.themeMode, SettingsStore.themeLight);

    await HiveBoxes.settingsBox.put(SettingsStore.themeModeKey, 'nonsense');

    expect(settings.themeMode, SettingsStore.themeLight);
  });

  test('settings: the look is remembered', () async {
    var told = 0;
    settings.addListener(() => told++);

    await settings.setThemeMode(SettingsStore.themeDark);

    expect(settings.themeMode, SettingsStore.themeDark);
    expect(
      SettingsStore(HiveBoxes.settingsBox).themeMode,
      SettingsStore.themeDark,
    );
    // The app listens to the store, so the theme changes at once.
    expect(told, 1);

    await settings.setThemeMode(SettingsStore.themeSystem);

    expect(
      SettingsStore(HiveBoxes.settingsBox).themeMode,
      SettingsStore.themeSystem,
    );
  });

  test('settings: an unknown look falls back to light', () async {
    await settings.setThemeMode('purple');

    expect(settings.themeMode, SettingsStore.themeLight);
  });

  test('settings: the fake call sound is remembered', () async {
    await settings.setFakeCallSound(false);

    expect(settings.fakeCallSound, isFalse);
    expect(SettingsStore(HiveBoxes.settingsBox).fakeCallSound, isFalse);
  });
}
