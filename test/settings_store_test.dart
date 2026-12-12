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
}
