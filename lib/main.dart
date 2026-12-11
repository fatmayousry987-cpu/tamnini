// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app.dart';
import 'core/storage/hive_boxes.dart';
import 'core/time/clock.dart';
import 'features/contacts/data/contacts_store.dart';
import 'features/notifications/data/local_notification_scheduler.dart';
import 'features/settings/data/settings_store.dart';
import 'features/trip/application/trip_controller.dart';
import 'features/trip/data/trip_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveBoxes.init();
  // The timezone database must be loaded before the scheduler uses a zone.
  tz.initializeTimeZones();

  final notifications = LocalNotificationScheduler();
  try {
    await notifications.init();
  } catch (error, stackTrace) {
    // The app must open even when notifications fail.
    debugPrint('Notification init failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  final settings = SettingsStore(HiveBoxes.settingsBox);
  final controller = TripController(
    store: TripStore(HiveBoxes.tripBox),
    scheduler: notifications,
    clock: const SystemClock(),
    settings: settings,
  );
  await controller.restore();

  runApp(
    ProviderScope(
      child: TamanniApp(
        controller: controller,
        contactsStore: ContactsStore(HiveBoxes.contactsBox),
        settingsStore: settings,
        notifications: notifications,
      ),
    ),
  );
}
