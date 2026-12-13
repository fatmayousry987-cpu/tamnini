// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamnini/core/theme/app_colors.dart';
import 'package:tamnini/core/theme/app_theme.dart';
import 'package:tamnini/core/time/clock.dart';
import 'package:tamnini/core/widgets/app_frame.dart';
import 'package:tamnini/features/fake_call/data/fake_call_ringer.dart';
import 'package:tamnini/features/fake_call/presentation/fake_call_screen.dart';

const List<Size> _sizes = [Size(320, 568), Size(360, 800), Size(800, 1280)];

/// A clock that the test moves by hand.
class _FakeClock implements Clock {
  _FakeClock(this._nowUtc);

  DateTime _nowUtc;

  void advance(Duration by) => _nowUtc = _nowUtc.add(by);

  @override
  DateTime nowUtc() => _nowUtc;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<String> calls = [];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final clock = _FakeClock(DateTime.utc(2026, 12, 13, 12));

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(FakeCallRinger.channel, (call) async {
      calls.add(call.method);
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(FakeCallRinger.channel, null);
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen,
    Size size,
  ) async {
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

  Widget fakeCall({bool sound = true}) => FakeCallScreen(
    callerName: 'ماما',
    soundAndVibration: sound,
    clock: clock,
  );

  /// An app where a button opens the call, so the call can go back.
  Widget host({bool sound = true}) => MaterialApp(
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
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => fakeCall(sound: sound),
            ),
          ),
          child: const Text('افتحي'),
        ),
      ),
    ),
  );

  Future<void> openCall(WidgetTester tester) async {
    await tester.tap(find.text('افتحي'));
    await tester.pumpAndSettle();
  }

  testWidgets('fake call: the ringing screen fits every size', (tester) async {
    for (final size in _sizes) {
      await pumpScreen(tester, fakeCall(), size);
      expect(tester.takeException(), isNull, reason: 'call at $size');

      expect(find.text('مكالمة واردة'), findsOneWidget, reason: 'label $size');
      expect(find.text('ماما'), findsOneWidget, reason: 'name $size');
      expect(find.text('موبايل'), findsOneWidget, reason: 'mobile $size');
      expect(find.text('رد'), findsOneWidget, reason: 'answer $size');
      expect(find.text('رفض'), findsOneWidget, reason: 'decline $size');

      // Both round buttons are large targets, and their labels are readable.
      for (final key in [
        FakeCallScreen.answerKey,
        FakeCallScreen.declineKey,
      ]) {
        final button = find.descendant(
          of: find.byKey(key),
          matching: find.byType(Material),
        );
        expect(button, findsOneWidget, reason: 'button $key at $size');
        final buttonSize = tester.getSize(button);
        expect(
          buttonSize.width,
          greaterThanOrEqualTo(56),
          reason: 'button width $key at $size',
        );
        expect(
          buttonSize.height,
          greaterThanOrEqualTo(56),
          reason: 'button height $key at $size',
        );
      }

      final label = tester.widget<Text>(find.text('رد'));
      expect(
        label.style?.fontSize,
        greaterThanOrEqualTo(AppText.button.sp),
        reason: 'answer label size $size',
      );

      Color? buttonColor(Key key) => tester
          .widget<Material>(
            find.descendant(of: find.byKey(key), matching: find.byType(Material)),
          )
          .color;
      expect(
        buttonColor(FakeCallScreen.answerKey),
        AppColors.callGreen,
        reason: 'answer color $size',
      );
      expect(
        buttonColor(FakeCallScreen.declineKey),
        AppColors.callRed,
        reason: 'decline color $size',
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });

  testWidgets('fake call: the phone rings when the screen opens', (
    tester,
  ) async {
    await pumpScreen(tester, host(), const Size(360, 800));
    await openCall(tester);

    expect(calls, contains('startRinging'));

    // The phone stops when the app goes to the back.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(calls, contains('stopRinging'));
  });

  testWidgets('fake call: decline closes the screen and stops the ring', (
    tester,
  ) async {
    await pumpScreen(tester, host(), const Size(360, 800));
    await openCall(tester);
    expect(calls, contains('startRinging'));

    await tester.ensureVisible(find.byKey(FakeCallScreen.declineKey));
    await tester.pump();
    await tester.tap(find.byKey(FakeCallScreen.declineKey));
    await tester.pumpAndSettle();

    expect(find.text('مكالمة واردة'), findsNothing);
    expect(find.text('افتحي'), findsOneWidget);
    expect(calls, contains('stopRinging'));
  });

  testWidgets('fake call: the answer button answers and shows the timer', (
    tester,
  ) async {
    await pumpScreen(tester, host(), const Size(360, 800));
    await openCall(tester);

    await tester.tap(find.byKey(FakeCallScreen.answerKey));
    await tester.pump();
    expect(tester.takeException(), isNull);

    expect(find.text('مكالمة واردة'), findsNothing);
    expect(find.byKey(FakeCallScreen.timerKey), findsOneWidget);
    expect(find.text('٠٠:٠٠'), findsOneWidget);
    expect(find.byKey(FakeCallScreen.endCallKey), findsOneWidget);
    expect(calls, contains('stopRinging'));

    // The timer counts from the answer time.
    clock.advance(const Duration(minutes: 1, seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('٠١:٠٥'), findsOneWidget);

    await tester.tap(find.byKey(FakeCallScreen.endCallKey));
    await tester.pumpAndSettle();
    expect(find.byKey(FakeCallScreen.timerKey), findsNothing);
    expect(find.text('افتحي'), findsOneWidget);
  });

  testWidgets('fake call: leaving the screen stops the ring', (tester) async {
    await pumpScreen(tester, host(), const Size(360, 800));
    await openCall(tester);
    expect(calls, contains('startRinging'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(calls, contains('stopRinging'));
  });

  testWidgets('fake call: no ring when the setting is off', (tester) async {
    await pumpScreen(tester, host(sound: false), const Size(360, 800));
    await openCall(tester);

    expect(calls, isNot(contains('startRinging')));
  });
}
