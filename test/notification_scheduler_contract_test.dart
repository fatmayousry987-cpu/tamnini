import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/features/notifications/domain/notification_scheduler.dart';

import 'fakes/fake_notification_scheduler.dart';

void main() {
  final firstEndsAt = DateTime.utc(2026, 12, 10, 12, 20);
  final secondEndsAt = DateTime.utc(2026, 12, 10, 12, 30);

  test('fake: schedule then cancel leaves nothing scheduled', () async {
    final NotificationScheduler scheduler = FakeNotificationScheduler();

    await scheduler.scheduleArrivalCheck(firstEndsAt);
    await scheduler.cancelArrivalCheck();

    expect((scheduler as FakeNotificationScheduler).scheduledEndsAt, isNull);
  });

  test('fake: scheduling twice keeps only the latest endsAt', () async {
    final scheduler = FakeNotificationScheduler();

    await scheduler.scheduleArrivalCheck(firstEndsAt);
    await scheduler.scheduleArrivalCheck(secondEndsAt);

    expect(scheduler.scheduledEndsAt, secondEndsAt);
    expect(scheduler.scheduleCalls, hasLength(2));
  });

  test('fake: permissions are asked and reported', () async {
    final scheduler = FakeNotificationScheduler();

    expect(await scheduler.requestPermissions(), isTrue);

    scheduler.permissionGranted = false;
    expect(await scheduler.requestPermissions(), isFalse);
    expect(scheduler.requestPermissionCalls, 2);
  });

  test('fake: exact alarms are asked for and reported', () async {
    final scheduler = FakeNotificationScheduler();

    expect(await scheduler.canScheduleExactly(), isTrue);
    expect(await scheduler.requestExactAlarmPermission(), isTrue);
    expect(scheduler.requestExactCalls, 1);

    scheduler.exactAllowed = false;
    expect(await scheduler.requestExactAlarmPermission(), isFalse);
    expect(await scheduler.canScheduleExactly(), isFalse);
  });

  test('fake: showNow counts the call', () async {
    final scheduler = FakeNotificationScheduler();

    await scheduler.showNow();

    expect(scheduler.showNowCalls, 1);
  });
}
