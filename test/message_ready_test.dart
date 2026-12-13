// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:tamnini/core/storage/hive_boxes.dart';
import 'package:tamnini/core/theme/app_theme.dart';
import 'package:tamnini/core/widgets/app_frame.dart';
import 'package:tamnini/features/contacts/data/contacts_store.dart';
import 'package:tamnini/features/contacts/domain/contact.dart';
import 'package:tamnini/features/escalation/domain/escalation_message.dart';
import 'package:tamnini/features/escalation/presentation/escalation_screen.dart';
import 'package:tamnini/features/escalation/presentation/message_ready_screen.dart';
import 'package:tamnini/features/settings/data/settings_store.dart';
import 'package:tamnini/features/trip/application/trip_controller.dart';
import 'package:tamnini/features/trip/data/trip_store.dart';

import 'fakes/fake_clock.dart';
import 'fakes/fake_internet_check.dart';
import 'fakes/fake_notification_scheduler.dart';

/// A small phone and a tablet.
const List<Size> _sizes = [Size(320, 568), Size(800, 1280)];

const Contact _mama = Contact(id: 'c1', name: 'ماما', phone: '01000000000');
const Contact _baba = Contact(id: 'c2', name: 'بابا', phone: '01000000001');

void main() {
  late Directory tempDir;
  late TripController controller;
  late ContactsStore contactsStore;
  late SettingsStore settingsStore;

  final startTime = DateTime.utc(2026, 12, 12, 12);

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('message_ready_test');
    await HiveBoxes.initForTest(tempDir.path);
    settingsStore = SettingsStore(HiveBoxes.settingsBox);
    contactsStore = ContactsStore(HiveBoxes.contactsBox);
    await settingsStore.setUserName('فاطمة');
    await contactsStore.upsert(_mama);
    controller = TripController(
      store: TripStore(HiveBoxes.tripBox),
      scheduler: FakeNotificationScheduler(),
      clock: FakeClock(startTime),
      settings: settingsStore,
    );
  });

  tearDown(() async {
    await Hive.close();
    tempDir.deleteSync(recursive: true);
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
    await tester.pump(const Duration(milliseconds: 50));
  }

  Widget readyScreen({
    SendChannel channel = SendChannel.sms,
    VoidCallback? onOpenAgain,
    VoidCallback? onBack,
    VoidCallback? onHome,
  }) => MessageReadyScreen(
    contact: _mama,
    channel: channel,
    message: EscalationMessage.buildShort(name: 'فاطمة'),
    onOpenAgain: onOpenAgain ?? () {},
    onBack: onBack ?? () {},
    onHome: onHome ?? () {},
  );

  testWidgets('message ready: the screen fits a small phone and a tablet', (
    tester,
  ) async {
    for (final size in _sizes) {
      await pumpScreen(tester, readyScreen(), size);

      // No clipped or overflowing part, with no keyboard in the way.
      expect(tester.takeException(), isNull, reason: 'ready at $size');

      expect(
        find.text('الرسالة جاهزة في الرسائل'),
        findsOneWidget,
        reason: 'title at $size',
      );
      expect(
        find.text('الرسالة لـ ماما'),
        findsOneWidget,
        reason: 'contact at $size',
      );
      expect(
        find.text(EscalationMessage.buildShort(name: 'فاطمة')),
        findsOneWidget,
        reason: 'message at $size',
      );
      expect(
        find.text(
          'افتحي تطبيق الرسائل ودوسي إرسال بنفسك. إحنا مش بنبعت حاجة عنك.',
        ),
        findsOneWidget,
        reason: 'send note at $size',
      );

      // Every button is reachable by scrolling.
      await tester.ensureVisible(find.byKey(MessageReadyScreen.againKey));
      await tester.pump();
      await tester.ensureVisible(find.byKey(MessageReadyScreen.backKey));
      await tester.pump();
      await tester.ensureVisible(find.byKey(MessageReadyScreen.homeKey));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'buttons at $size');

      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('message ready: all three buttons work', (tester) async {
    var again = 0;
    var back = 0;
    var home = 0;

    await pumpScreen(
      tester,
      readyScreen(
        onOpenAgain: () => again++,
        onBack: () => back++,
        onHome: () => home++,
      ),
      const Size(360, 800),
    );

    await tester.ensureVisible(find.byKey(MessageReadyScreen.againKey));
    await tester.pump();
    await tester.tap(find.byKey(MessageReadyScreen.againKey));
    await tester.pump();
    expect(again, 1);
    expect(back, 0);
    expect(home, 0);

    await tester.ensureVisible(find.byKey(MessageReadyScreen.backKey));
    await tester.pump();
    await tester.tap(find.byKey(MessageReadyScreen.backKey));
    await tester.pump();
    expect(back, 1);
    expect(home, 0);

    await tester.ensureVisible(find.byKey(MessageReadyScreen.homeKey));
    await tester.pump();
    await tester.tap(find.byKey(MessageReadyScreen.homeKey));
    await tester.pump();
    expect(home, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('message ready: names WhatsApp when WhatsApp opened', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      readyScreen(channel: SendChannel.whatsapp),
      const Size(360, 800),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('الرسالة جاهزة في واتساب'), findsOneWidget);
    expect(find.textContaining('واتساب ودوسي إرسال'), findsOneWidget);
  });

  testWidgets('message ready: it opens after the message app opens', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await controller.startTrip();
      await controller.escalate();
    });

    final opened = <Uri>[];
    Future<bool> fakeLaunch(Uri uri) async {
      opened.add(uri);
      return true;
    }

    await pumpScreen(
      tester,
      EscalationScreen(
        controller: controller,
        contactsStore: contactsStore,
        settingsStore: settingsStore,
        internetCheck: FakeInternetCheck(online: true),
        launchLink: fakeLaunch,
      ),
      const Size(320, 568),
    );
    expect(tester.takeException(), isNull);

    // The send buttons wait for the location, 8 seconds at most.
    await tester.pump(const Duration(seconds: 9));

    // Open the messages app for the only contact.
    await tester.ensureVisible(find.text('رسالة SMS'));
    await tester.pump();
    await tester.tap(find.text('رسالة SMS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(opened, hasLength(1));
    expect(opened.single.scheme, 'sms');
    expect(find.text('الرسالة جاهزة في الرسائل'), findsOneWidget);
    expect(find.text('الرسالة لـ ماما'), findsOneWidget);

    // The ready text is the short SMS, with the name, in one segment.
    final body = Uri.decodeComponent(
      opened.single.query.substring('body='.length),
    );
    expect(body, EscalationMessage.buildShort(name: 'فاطمة'));
    expect(
      body.runes.length,
      lessThanOrEqualTo(EscalationMessage.maxShortLength),
    );

    // The screen opens the message again with the same link.
    await tester.ensureVisible(find.byKey(MessageReadyScreen.againKey));
    await tester.pump();
    await tester.tap(find.byKey(MessageReadyScreen.againKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(opened, hasLength(2));
    expect(opened.last.toString(), opened.first.toString());
    expect(find.text('الرسالة جاهزة في الرسائل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('contacts: back from the ready screen opens the second contact', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await contactsStore.upsert(_baba);
      await controller.startTrip();
      await controller.escalate();
    });

    final opened = <Uri>[];
    Future<bool> fakeLaunch(Uri uri) async {
      opened.add(uri);
      return true;
    }

    await pumpScreen(
      tester,
      EscalationScreen(
        controller: controller,
        contactsStore: contactsStore,
        settingsStore: settingsStore,
        internetCheck: FakeInternetCheck(online: false),
        launchLink: fakeLaunch,
      ),
      const Size(360, 800),
    );
    await tester.pump(const Duration(seconds: 9));

    // Open the messages app for the first contact.
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('contact-c1-sms')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('contact-c1-sms')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(opened, hasLength(1));
    expect(find.text('الرسالة لـ ماما'), findsOneWidget);

    // Back to the list: the first contact is marked and both can be opened.
    await tester.ensureVisible(find.byKey(MessageReadyScreen.backKey));
    await tester.pump();
    await tester.tap(find.byKey(MessageReadyScreen.backKey));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('الرسالة جاهزة في الرسائل'), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('contact-c1-sms')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('contact-c2-sms')),
      findsOneWidget,
    );

    // Open the messages app for the second contact.
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('contact-c2-sms')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('contact-c2-sms')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(opened, hasLength(2));
    expect(find.text('الرسالة لـ بابا'), findsOneWidget);
    expect(find.text('الرسالة جاهزة في الرسائل'), findsOneWidget);
  });

  testWidgets('sos alert: the alert and ready screens use the SOS wording', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await controller.startTrip();
      await controller.escalate(isSos: true);
    });

    final opened = <Uri>[];
    Future<bool> fakeLaunch(Uri uri) async {
      opened.add(uri);
      return true;
    }

    await pumpScreen(
      tester,
      EscalationScreen(
        controller: controller,
        contactsStore: contactsStore,
        settingsStore: settingsStore,
        internetCheck: FakeInternetCheck(online: true),
        launchLink: fakeLaunch,
      ),
      const Size(360, 800),
    );
    await tester.pump(const Duration(milliseconds: 100));
    // The send buttons wait for the location, 8 seconds at most.
    await tester.pump(const Duration(seconds: 9));

    expect(tester.takeException(), isNull);
    expect(find.text('طلب استغاثة'), findsOneWidget);
    expect(find.textContaining('دوست زرار الاستغاثة'), findsOneWidget);
    expect(find.textContaining('مشواري خلص'), findsNothing);

    await tester.ensureVisible(find.text('رسالة SMS'));
    await tester.pump();
    await tester.tap(find.text('رسالة SMS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(find.text('رسالة الاستغاثة جاهزة في الرسائل'), findsOneWidget);
    expect(find.textContaining('مشواري خلص'), findsNothing);

    final body = Uri.decodeComponent(
      opened.single.query.substring('body='.length),
    );
    expect(body, EscalationMessage.buildShort(name: 'فاطمة', isSos: true));
  });

  testWidgets('message ready: a failed open stays on the alert screen', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await controller.startTrip();
      await controller.escalate();
    });

    await pumpScreen(
      tester,
      EscalationScreen(
        controller: controller,
        contactsStore: contactsStore,
        settingsStore: settingsStore,
        internetCheck: FakeInternetCheck(online: false),
        launchLink: (uri) async => false,
      ),
      const Size(360, 800),
    );
    await tester.pump(const Duration(seconds: 9));

    await tester.ensureVisible(find.text('رسالة SMS'));
    await tester.pump();
    await tester.tap(find.text('رسالة SMS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(find.text('الرسالة جاهزة في الرسائل'), findsNothing);
    expect(find.text('تعذر فتح الرسائل'), findsOneWidget);
  });
}
