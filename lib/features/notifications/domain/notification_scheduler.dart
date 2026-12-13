/// Schedules the arrival check notification. Pure Dart, no Flutter import.
abstract interface class NotificationScheduler {
  /// Prepares the plugin and the Android channel.
  Future<void> init();

  /// Asks for POST_NOTIFICATIONS.
  /// Returns true only when notifications are allowed.
  Future<bool> requestPermissions();

  /// True when Android lets the app set an alarm at an exact minute.
  Future<bool> canScheduleExactly();

  /// Opens the phone screen for the exact alarm permission.
  /// Returns true when the phone allows it after she answers.
  Future<bool> requestExactAlarmPermission();

  /// Shows a test notification now.
  Future<void> showNow();

  /// Schedules the arrival check at [endsAtUtc].
  Future<void> scheduleArrivalCheck(DateTime endsAtUtc);

  /// Removes the arrival check notification.
  Future<void> cancelArrivalCheck();
}
