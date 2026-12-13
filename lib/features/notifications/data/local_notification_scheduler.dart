import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/clock.dart';
import '../domain/notification_scheduler.dart';
import 'notification_texts.dart';

/// Schedules with flutter_local_notifications. The OS fires the alarm.
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler([this._clock = const SystemClock()]);

  static const int arrivalCheckId = 1001;
  static const int testId = 1002;

  static const String channelId = 'arrival_check';
  static const String channelName = 'تذكير الوصول';

  final Clock _clock;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;
    // The timezone database must be loaded and finished before a zone is used.
    tzdata.initializeTimeZones();
    // UTC is a constant location, so no name lookup is needed. We always pass
    // an absolute instant, so scheduling in UTC is correct.
    tz.setLocalLocation(tz.UTC);

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);
    await _android?.createNotificationChannel(_channel);
    _initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    final android = _android;
    if (android == null) return false;

    final asked = await android.requestNotificationsPermission();
    if (asked != null) return asked;
    // Android 12 and older have no notification dialog, so the request
    // returns nothing there. Read the phone's switch instead, or the app
    // would say the notifications are off when they are on.
    return await android.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> canScheduleExactly() async {
    final android = _android;
    if (android == null) return false;
    return await android.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<bool> requestExactAlarmPermission() async {
    final android = _android;
    if (android == null) return false;
    await android.requestExactAlarmsPermission();
    // The answer comes back only after she leaves the phone settings screen.
    return canScheduleExactly();
  }

  @override
  Future<void> showNow() async {
    await _plugin.show(
      id: testId,
      title: NotificationTexts.title,
      body: NotificationTexts.testBody,
      notificationDetails: _details,
    );
  }

  @override
  Future<void> scheduleArrivalCheck(DateTime endsAtUtc) async {
    final endsAt = endsAtUtc.toUtc();
    await cancelArrivalCheck();

    // A time in the past cannot be scheduled, so show it now.
    if (!endsAt.isAfter(_clock.nowUtc())) {
      debugPrint('Notification: endsAt is not in the future, showing now');
      await _plugin.show(
        id: arrivalCheckId,
        title: NotificationTexts.title,
        body: NotificationTexts.body,
        notificationDetails: _details,
      );
      return;
    }

    final canBeExact = await canScheduleExactly();
    final mode = canBeExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    debugPrint(
      'Notification: arrival check scheduled in '
      '${canBeExact ? 'exact' : 'inexact'} mode',
    );
    if (!canBeExact) {
      // The phone batches inexact alarms, so the reminder can arrive late.
      debugPrint('Notification: exact alarms are not allowed on this phone');
    }

    await _plugin.zonedSchedule(
      id: arrivalCheckId,
      title: NotificationTexts.title,
      body: NotificationTexts.body,
      scheduledDate: tz.TZDateTime.from(endsAt, tz.UTC),
      notificationDetails: _details,
      androidScheduleMode: mode,
    );
  }

  @override
  Future<void> cancelArrivalCheck() async {
    await _plugin.cancel(id: arrivalCheckId);
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'تذكير بالوصول بعد نهاية المشوار',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      );

  static const NotificationDetails _details = NotificationDetails(
    android: _androidDetails,
  );

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    channelId,
    channelName,
    description: 'تذكير بالوصول بعد نهاية المشوار',
    importance: Importance.max,
  );
}
