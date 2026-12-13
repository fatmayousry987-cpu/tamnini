// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:tamnini/app.dart';
import 'package:tamnini/core/storage/hive_boxes.dart';
import 'package:tamnini/core/theme/app_colors.dart';
import 'package:tamnini/core/theme/app_palette.dart';
import 'package:tamnini/core/theme/app_theme.dart';
import 'package:tamnini/core/widgets/app_frame.dart';
import 'package:tamnini/features/arrival_check/presentation/arrival_check_screen.dart';
import 'package:tamnini/features/contacts/data/contacts_store.dart';
import 'package:tamnini/features/contacts/domain/contact.dart';
import 'package:tamnini/features/escalation/domain/escalation_message.dart';
import 'package:tamnini/features/escalation/presentation/escalation_screen.dart';
import 'package:tamnini/features/escalation/presentation/message_ready_screen.dart';
import 'package:tamnini/features/fake_call/presentation/fake_call_screen.dart';
import 'package:tamnini/features/home/presentation/home_screen.dart';
import 'package:tamnini/features/onboarding/presentation/contacts_screen.dart';
import 'package:tamnini/features/onboarding/presentation/onboarding_screen.dart';
import 'package:tamnini/features/onboarding/presentation/permissions_screen.dart';
import 'package:tamnini/features/settings/data/settings_store.dart';
import 'package:tamnini/features/settings/presentation/settings_screen.dart';
import 'package:tamnini/features/trip/application/trip_controller.dart';
import 'package:tamnini/features/trip/data/trip_store.dart';
import 'package:tamnini/features/trip/domain/trip_state.dart';
import 'package:tamnini/features/trip/presentation/trip_screen.dart';

import 'fakes/fake_clock.dart';
import 'fakes/fake_internet_check.dart';
import 'fakes/fake_notification_scheduler.dart';

const List<Size> _sizes = [Size(320, 568), Size(800, 1280)];

/// A settings store for widget tests: the look stays in memory, because a
/// Hive write that starts inside a widget test blocks `Hive.close`.
class _MemorySettingsStore extends SettingsStore {
  _MemorySettingsStore(super.box);

  String _mode = SettingsStore.themeLight;

  @override
  String get themeMode => _mode;

  @override
  Future<void> setThemeMode(String mode) async {
    _mode = mode == SettingsStore.themeDark || mode == SettingsStore.themeSystem
        ? mode
        : SettingsStore.themeLight;
    notifyListeners();
  }
}

/// The contrast of two colors, from 1 (the same color) to 21 (black on white).
double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  late Directory tempDir;
  late TripController controller;
  late FakeNotificationScheduler scheduler;
  late FakeClock clock;
  late ContactsStore contactsStore;
  late SettingsStore settingsStore;

  final startTime = DateTime.utc(2026, 12, 13, 12);
  const contact = Contact(id: 'c1', name: 'ماما', phone: '01000000000');

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('theme_test');
    await HiveBoxes.initForTest(tempDir.path);
    settingsStore = SettingsStore(HiveBoxes.settingsBox);
    contactsStore = ContactsStore(HiveBoxes.contactsBox);
    await contactsStore.upsert(contact);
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

  /// Pumps [screen] in [brightness] at [size], with a large text scale.
  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen,
    Size size, {
    Brightness brightness = Brightness.dark,
  }) async {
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
        theme: buildAppTheme(brightness: brightness),
        builder: (context, child) =>
            AppFrame(child: child ?? const SizedBox.shrink()),
        home: screen,
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
  }

  testWidgets('theme: every idle screen fits the dark theme', (tester) async {
    await tester.runAsync(() => settingsStore.setOnboardingDone(true));

    final screens = <String, Widget>{
      'home': HomeScreen(
        controller: controller,
        contactsStore: contactsStore,
        settingsStore: settingsStore,
        notifications: scheduler,
      ),
      'settings': SettingsScreen(
        settingsStore: settingsStore,
        contactsStore: contactsStore,
        persist: false,
      ),
      'onboarding': OnboardingScreen(settingsStore: settingsStore),
      'permissions': PermissionsScreen(notifications: scheduler),
      'contacts': ContactsScreen(
        contactsStore: contactsStore,
        settingsStore: settingsStore,
      ),
      'fake call': const FakeCallScreen(
        callerName: 'ماما',
        soundAndVibration: false,
      ),
    };

    for (final entry in screens.entries) {
      for (final size in _sizes) {
        await pumpScreen(tester, entry.value, size);
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key} in dark at $size',
        );
        await disposeScreen(tester);
      }
    }
  });

  testWidgets('theme: the trip screens fit the dark theme', (tester) async {
    await tester.runAsync(() => controller.startTrip());

    for (final size in _sizes) {
      await pumpScreen(
        tester,
        TripScreen(controller: controller, clock: clock),
        size,
      );
      expect(tester.takeException(), isNull, reason: 'trip in dark at $size');
      await disposeScreen(tester);
    }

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
      await pumpScreen(
        tester,
        ArrivalCheckScreen(controller: controller, clock: clock),
        size,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'arrival in dark at $size',
      );
      await disposeScreen(tester);
    }
  });

  testWidgets('theme: the alert screens fit the dark theme', (tester) async {
    await tester.runAsync(() async {
      await contactsStore.upsert(
        const Contact(id: 'c2', name: 'أختي', phone: '01111111111'),
      );
      await controller.startTrip();
      await controller.escalate();
    });

    for (final size in _sizes) {
      await pumpScreen(
        tester,
        EscalationScreen(
          controller: controller,
          contactsStore: contactsStore,
          settingsStore: settingsStore,
          internetCheck: FakeInternetCheck(online: true),
        ),
        size,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'escalation in dark at $size',
      );
      await disposeScreen(tester);
    }

    for (final size in _sizes) {
      await pumpScreen(
        tester,
        MessageReadyScreen(
          contact: contact,
          channel: SendChannel.sms,
          message: 'نص الرسالة',
          onOpenAgain: () {},
          onBack: () {},
          onHome: () {},
        ),
        size,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'message ready in dark at $size',
      );
      await disposeScreen(tester);
    }
  });

  testWidgets('theme: the text keeps 4.5:1 in both themes', (tester) async {
    void check(String name, Color text, Color background) {
      expect(
        _contrast(text, background),
        greaterThanOrEqualTo(4.5),
        reason: name,
      );
    }

    for (final palette in [AppPalette.light, AppPalette.dark]) {
      final themeName = palette == AppPalette.light ? 'light' : 'dark';
      check('$themeName: text on a card', palette.text, palette.surface);
      check('$themeName: text on the page', palette.text, palette.background);
      check(
        '$themeName: muted text on a card',
        palette.textMuted,
        palette.surface,
      );
      check(
        '$themeName: muted text on the page',
        palette.textMuted,
        palette.background,
      );
      check(
        '$themeName: a main button label',
        palette.onPrimary,
        palette.primary,
      );
      check(
        '$themeName: a tinted button label',
        palette.primaryDark,
        palette.surfaceTint,
      );
      check('$themeName: the SOS label', palette.onPrimary, palette.error);
    }

    // The call screen keeps white text on its fixed gradient in both themes.
    for (final background in [
      AppColors.callGradientTop,
      AppColors.callGradientBottom,
    ]) {
      expect(
        _contrast(AppColors.callOn, background),
        greaterThanOrEqualTo(4.5),
        reason: 'call text on $background',
      );
    }
  });

  testWidgets('theme: the home button switches to the dark look', (
    tester,
  ) async {
    await tester.runAsync(() => settingsStore.setOnboardingDone(true));
    final themeStore = _MemorySettingsStore(HiveBoxes.settingsBox);

    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      TamanniApp(
        controller: controller,
        contactsStore: contactsStore,
        settingsStore: themeStore,
        notifications: scheduler,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(themeStore.themeMode, SettingsStore.themeLight);
    expect(find.byKey(HomeScreen.themeToggleKey), findsOneWidget);

    await tester.tap(find.byKey(HomeScreen.themeToggleKey));
    await tester.pump();
    // The theme change animates, so let the animation finish.
    await tester.pump(const Duration(milliseconds: 300));

    expect(themeStore.themeMode, SettingsStore.themeDark);
    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);

    // The same button brings the light look back.
    await tester.tap(find.byKey(HomeScreen.themeToggleKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(themeStore.themeMode, SettingsStore.themeLight);
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.light,
    );
  });
}
