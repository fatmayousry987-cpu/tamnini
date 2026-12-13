import 'package:tamnini/features/notifications/domain/notification_scheduler.dart';

/// A scheduler that keeps the calls in memory. Used by contract tests.
class FakeNotificationScheduler implements NotificationScheduler {
  bool initCalled = false;
  bool permissionGranted = true;
  int requestPermissionCalls = 0;

  /// True when the fake phone allows alarms at an exact minute.
  bool exactAllowed = true;
  int requestExactCalls = 0;
  int showNowCalls = 0;

  /// The latest scheduled endsAt, or null when nothing is scheduled.
  DateTime? scheduledEndsAt;

  /// Every endsAt passed to scheduleArrivalCheck, oldest first.
  final List<DateTime> scheduleCalls = [];

  @override
  Future<void> init() async {
    initCalled = true;
  }

  @override
  Future<bool> requestPermissions() async {
    requestPermissionCalls++;
    return permissionGranted;
  }

  @override
  Future<bool> canScheduleExactly() async => exactAllowed;

  @override
  Future<bool> requestExactAlarmPermission() async {
    requestExactCalls++;
    return exactAllowed;
  }

  @override
  Future<void> showNow() async {
    showNowCalls++;
  }

  @override
  Future<void> scheduleArrivalCheck(DateTime endsAtUtc) async {
    final endsAt = endsAtUtc.toUtc();
    scheduleCalls.add(endsAt);
    scheduledEndsAt = endsAt;
  }

  @override
  Future<void> cancelArrivalCheck() async {
    scheduledEndsAt = null;
  }
}
