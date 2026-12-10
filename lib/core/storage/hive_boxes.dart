import 'package:hive_flutter/hive_flutter.dart';

/// The Hive boxes used by the app. Plain Maps only, no adapters.
abstract final class HiveBoxes {
  static const String trip = 'trip';
  static const String contacts = 'contacts';
  static const String settings = 'settings';

  /// The open trip box.
  static late Box<dynamic> tripBox;

  /// The open contacts box.
  static late Box<dynamic> contactsBox;

  /// The open settings box.
  static late Box<dynamic> settingsBox;

  /// Opens the boxes for the app.
  static Future<void> init() async {
    await Hive.initFlutter();
    await _openAll();
  }

  /// Opens the boxes in [path]. Tests use this, so no Flutter bindings needed.
  static Future<void> initForTest(String path) async {
    Hive.init(path);
    await _openAll();
  }

  static Future<void> _openAll() async {
    tripBox = await _open(trip);
    contactsBox = await _open(contacts);
    settingsBox = await _open(settings);
  }

  static Future<Box<dynamic>> _open(String name) async {
    if (Hive.isBoxOpen(name)) {
      return Hive.box<dynamic>(name);
    }
    return Hive.openBox<dynamic>(name);
  }
}
