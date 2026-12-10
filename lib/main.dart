// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app.dart';
import 'features/notifications/data/local_notification_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  // The timezone database must be loaded before the scheduler uses a zone.
  tz.initializeTimeZones();
  try {
    await LocalNotificationScheduler().init();
  } catch (error, stackTrace) {
    // The app must open even when notifications fail.
    debugPrint('Notification init failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
  runApp(const ProviderScope(child: TamanniApp()));
}
