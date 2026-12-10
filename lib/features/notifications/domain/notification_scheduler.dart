/// Schedules the arrival check notification. Pure Dart, no Flutter import.
abstract interface class NotificationScheduler {
  /// Prepares the plugin and the Android channel.
  Future<void> init();

  /// Asks for POST_NOTIFICATIONS and exact alarm access.
  /// Returns true only when notifications are allowed.
  Future<bool> requestPermissions();

  /// Shows a test notification now.
  Future<void> showNow();

  /// Schedules the arrival check at [endsAtUtc].
  Future<void> scheduleArrivalCheck(DateTime endsAtUtc);

  /// Removes the arrival check notification.
  Future<void> cancelArrivalCheck();
}
