// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:tamnini/core/storage/hive_boxes.dart';
import 'package:tamnini/core/theme/app_theme.dart';
import 'package:tamnini/core/widgets/app_frame.dart';
import 'package:tamnini/features/arrival_check/presentation/arrival_check_screen.dart';
import 'package:tamnini/features/contacts/data/contacts_store.dart';
import 'package:tamnini/features/contacts/domain/contact.dart';
import 'package:tamnini/features/escalation/data/internet_check.dart';
import 'package:tamnini/features/escalation/presentation/escalation_screen.dart';
import 'package:tamnini/features/home/presentation/home_screen.dart';
import 'package:tamnini/features/onboarding/presentation/contacts_screen.dart';
import 'package:tamnini/features/onboarding/presentation/onboarding_screen.dart';
import 'package:tamnini/features/onboarding/presentation/permissions_screen.dart';
import 'package:tamnini/features/settings/data/settings_store.dart';
import 'package:tamnini/features/trip/application/trip_controller.dart';
import 'package:tamnini/features/trip/data/trip_store.dart';
import 'package:tamnini/features/trip/domain/trip_state.dart';
import 'package:tamnini/features/trip/presentation/trip_screen.dart';

import 'fakes/fake_clock.dart';
import 'fakes/fake_internet_check.dart';
import 'fakes/fake_notification_scheduler.dart';

const List<Size> _sizes = [
  Size(320, 568),
  Size(360, 800),
  Size(411, 914),
  Size(600, 960),
  Size(800, 1280),
];

void main() {
  late Directory tempDir;
  late TripController controller;
  late FakeNotificationScheduler scheduler;
  late FakeClock clock;
  late ContactsStore contactsStore;
  late SettingsStore settingsStore;

  final startTime = DateTime.utc(2026, 12, 10, 12);

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('layout_test');
    await HiveBoxes.initForTest(tempDir.path);
    settingsStore = SettingsStore(HiveBoxes.settingsBox);
    contactsStore = ContactsStore(HiveBoxes.contactsBox);
    await contactsStore.upsert(
      const Contact(id: 'c1', name: 'ماما', phone: '01000000000'),
    );
    scheduler = FakeNotificationScheduler();
    clock = FakeClock(startTime);
    controller = TripController(
      store: TripStore(HiveBoxes.tripBox),
      scheduler: scheduler,
      clock: clock,
      settings: settingsStore,
    );
  });

  tearDown(() async {
    await Hive.close();
    tempDir.deleteSync(recursive: true);
  });

  /// Pumps [screen] inside the same frame the app uses.
  Future<void> pumpScreen(WidgetTester tester, Widget screen, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // A large system text scale: the frame must clamp it to 1.3.
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: buildAppTheme(),
        builder: (context, child) =>
            AppFrame(child: child ?? const SizedBox.shrink()),
        home: screen,
      ),
    );
    // Not pumpAndSettle: the trip screens have a periodic ticker.
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
  }

  Widget homeScreen() => HomeScreen(
    controller: controller,
    contactsStore: contactsStore,
    settingsStore: settingsStore,
    notifications: scheduler,
  );

  Widget tripScreen() => TripScreen(controller: controller, clock: clock);

  Widget arrivalScreen() =>
      ArrivalCheckScreen(controller: controller, clock: clock);

  Widget escalationScreen(InternetCheck internetCheck) => EscalationScreen(
    controller: controller,
    contactsStore: contactsStore,
    settingsStore: settingsStore,
    internetCheck: internetCheck,
  );

  testWidgets('layout: home fits small phone and tablet', (tester) async {
    for (final size in _sizes) {
      await pumpScreen(tester, homeScreen(), size);
      expect(tester.takeException(), isNull, reason: 'home at $size');

      // The cog is on the header and opens the settings screen.
      expect(
        find.byKey(HomeScreen.settingsKey),
        findsOneWidget,
        reason: 'settings cog at $size',
      );

      // The duration picker with its stepper and quick choices is on screen.
      final picker = find.byKey(HomeScreen.durationPickerKey);
      expect(picker, findsOneWidget, reason: 'picker at $size');
      expect(
        find.descendant(of: picker, matching: find.text('دقيقة')),
        findsOneWidget,
        reason: 'minutes label at $size',
      );
      for (final minutes in const ['١٠', '٢٠', '٣٠', '٤٠']) {
        expect(
          find.descendant(of: picker, matching: find.text(minutes)),
          findsWidgets,
          reason: 'choice $minutes at $size',
        );
      }

      await disposeScreen(tester);
    }
  });

  testWidgets('layout: trip fits small phone and tablet', (tester) async {
    await tester.runAsync(() => controller.startTrip());
    for (final size in _sizes) {
      await pumpScreen(tester, tripScreen(), size);
      expect(tester.takeException(), isNull, reason: 'trip at $size');

      // The simulated call button sits between the SOS block and arrival.
      expect(
        find.byKey(TripScreen.fakeCallKey),
        findsOneWidget,
        reason: 'fake call button at $size',
      );
      expect(
        find.text('مكالمة وهمية'),
        findsOneWidget,
        reason: 'fake call label at $size',
      );
      // The label is readable: 16 sp, semibold, with a phone icon beside it.
      expect(
        find.descendant(
          of: find.byKey(TripScreen.fakeCallKey),
          matching: find.byIcon(Icons.phone_in_talk),
        ),
        findsOneWidget,
        reason: 'fake call icon at $size',
      );
      final fakeCallLabel = tester.widget<Text>(find.text('مكالمة وهمية'));
      expect(
        fakeCallLabel.style?.fontSize,
        greaterThanOrEqualTo(AppText.button.sp),
        reason: 'fake call label size at $size',
      );
      expect(
        fakeCallLabel.style?.fontWeight,
        FontWeight.w600,
        reason: 'fake call label weight at $size',
      );
      await disposeScreen(tester);
    }
  });

  testWidgets('layout: arrival check fits small phone and tablet', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await TripStore(HiveBoxes.tripBox).save(
        TripArrivalPending(
          endsAt: startTime.subtract(const Duration(minutes: 5)),
          graceEndsAt: startTime.add(const Duration(seconds: 59)),
        ),
      );
      await controller.restore();
    });

    for (final size in _sizes) {
      await pumpScreen(tester, arrivalScreen(), size);
      expect(tester.takeException(), isNull, reason: 'arrival at $size');
      await disposeScreen(tester);
    }
  });

  testWidgets(
    'layout: escalation with two channels fits small phone and tablet',
    (tester) async {
      await tester.runAsync(() async {
        await contactsStore.upsert(
          const Contact(id: 'c2', name: 'أختي', phone: '01111111111'),
        );
        await controller.startTrip();
        await controller.escalate();
      });

      for (final online in const [true, false]) {
        final check = FakeInternetCheck(online: online);
        for (final size in _sizes) {
          await pumpScreen(tester, escalationScreen(check), size);
          // The send buttons wait for the location, 8 seconds at most.
          await tester.pump(const Duration(seconds: 9));
          expect(
            tester.takeException(),
            isNull,
            reason: 'escalation online=$online at $size',
          );

          // Two contacts, each with WhatsApp and SMS.
          expect(
            find.text('واتساب'),
            findsNWidgets(2),
            reason: 'whatsapp buttons at $size',
          );
          expect(
            find.text('رسالة SMS'),
            findsNWidgets(2),
            reason: 'sms buttons at $size',
          );
          expect(
            find.text(online ? 'فيه نت' : 'مفيش نت: الـ SMS بيشتغل من غير نت'),
            findsOneWidget,
            reason: 'internet line at $size',
          );
          expect(
            find.widgetWithText(FilledButton, online ? 'واتساب' : 'رسالة SMS'),
            findsNWidgets(2),
            reason: 'preferred button at $size',
          );

          await disposeScreen(tester);
        }
      }
    },
  );

  testWidgets('layout: onboarding fits small phone and tablet', (tester) async {
    for (final size in _sizes) {
      await pumpScreen(
        tester,
        OnboardingScreen(settingsStore: settingsStore),
        size,
      );
      expect(tester.takeException(), isNull, reason: 'onboarding at $size');

      // The first page, its dots and its buttons are on screen.
      expect(
        find.text('طمّنيني'),
        findsOneWidget,
        reason: 'welcome title at $size',
      );
      expect(
        find.byKey(OnboardingScreen.dotsKey),
        findsOneWidget,
        reason: 'dots at $size',
      );
      expect(
        find.byKey(OnboardingScreen.nextKey),
        findsOneWidget,
        reason: 'next button at $size',
      );
      expect(
        find.text('تخطّي'),
        findsOneWidget,
        reason: 'skip button at $size',
      );

      await disposeScreen(tester);
    }
  });

  testWidgets('layout: permissions fits small phone and tablet', (
    tester,
  ) async {
    for (final size in _sizes) {
      await pumpScreen(
        tester,
        PermissionsScreen(notifications: scheduler),
        size,
      );
      expect(tester.takeException(), isNull, reason: 'permissions at $size');

      expect(
        find.text('اسمحي بالإشعارات'),
        findsOneWidget,
        reason: 'notifications button at $size',
      );
      expect(
        find.text('اسمحي بالموقع'),
        findsOneWidget,
        reason: 'location button at $size',
      );
      expect(
        find.text('التالي'),
        findsOneWidget,
        reason: 'next button at $size',
      );

      await disposeScreen(tester);
    }
  });

  testWidgets('layout: contacts fits small phone and tablet', (tester) async {
    await tester.runAsync(
      () => contactsStore.upsert(
        const Contact(id: 'c2', name: 'أختي', phone: '01111111111'),
      ),
    );

    for (final size in _sizes) {
      await pumpScreen(
        tester,
        ContactsScreen(
          contactsStore: contactsStore,
          settingsStore: settingsStore,
        ),
        size,
      );
      expect(tester.takeException(), isNull, reason: 'contacts at $size');

      expect(
        find.text('جهات الاتصال'),
        findsOneWidget,
        reason: 'title at $size',
      );
      expect(
        find.text('ماما'),
        findsOneWidget,
        reason: 'first contact at $size',
      );
      expect(
        find.byKey(ContactsScreen.addKey),
        findsOneWidget,
        reason: 'add button at $size',
      );
      expect(
        find.byKey(ContactsScreen.saveKey),
        findsOneWidget,
        reason: 'save button at $size',
      );

      await disposeScreen(tester);
    }
  });

  testWidgets('layout: tablet keeps a phone width', (tester) async {
    await pumpScreen(tester, homeScreen(), const Size(800, 1280));

    final box = tester.getSize(find.byKey(AppFrame.contentKey));
    expect(box.width, lessThanOrEqualTo(AppFrame.maxWidth));

    final center = tester.getCenter(find.byKey(AppFrame.contentKey));
    expect(center.dx, closeTo(400, 1));

    // ScreenUtil must measure the capped box, not the 800 wide window.
    expect(ScreenUtil().screenWidth, lessThanOrEqualTo(AppFrame.maxWidth));
    expect(ScreenUtil().scaleWidth, lessThanOrEqualTo(1.4));

    await disposeScreen(tester);
  });
}
