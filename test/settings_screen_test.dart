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
import 'package:tamnini/features/onboarding/presentation/contacts_screen.dart';
import 'package:tamnini/features/settings/data/settings_store.dart';
import 'package:tamnini/features/settings/presentation/settings_screen.dart';

const List<Size> _sizes = [Size(320, 568), Size(360, 800), Size(800, 1280)];

/// The room the keyboard takes in the tests.
const double _keyboard = 300;

void main() {
  late Directory tempDir;
  late ContactsStore contactsStore;
  late SettingsStore settingsStore;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('settings_screen_test');
    await HiveBoxes.initForTest(tempDir.path);
    settingsStore = SettingsStore(HiveBoxes.settingsBox);
    contactsStore = ContactsStore(HiveBoxes.contactsBox);
    await settingsStore.setUserName('فاطمة');
    // Not «ماما», so the contact name finders stay unambiguous.
    await settingsStore.setFakeCallName('نور');
    await contactsStore.upsert(
      const Contact(id: 'c1', name: 'ماما', phone: '01000000000'),
    );
  });

  tearDown(() async {
    await Hive.close();
    tempDir.deleteSync(recursive: true);
  });

  // The storage writes are off: a Hive write inside a widget test blocks the
  // close in tearDown. The stores themselves have their own tests.
  Widget settingsScreen() => SettingsScreen(
    settingsStore: settingsStore,
    contactsStore: contactsStore,
    persist: false,
  );

  /// Pumps the settings screen on [size], with the keyboard up if asked.
  Future<void> pumpScreen(
    WidgetTester tester,
    Size size, {
    bool keyboard = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    if (keyboard) {
      tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
      addTearDown(tester.view.resetViewInsets);
    }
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
        home: settingsScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Pumps the dialog close.
  Future<void> pumpAfterWrite(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('settings: fits small phone and tablet', (tester) async {
    for (final size in _sizes) {
      await pumpScreen(tester, size);
      expect(tester.takeException(), isNull, reason: 'settings at $size');

      expect(find.text('الإعدادات'), findsOneWidget, reason: 'title at $size');
      expect(find.text('اسمك'), findsOneWidget, reason: 'name at $size');
      expect(find.text('فاطمة'), findsOneWidget, reason: 'saved name at $size');
      expect(
        find.text('جهات الاتصال'),
        findsOneWidget,
        reason: 'contacts at $size',
      );
      // The saved contact and the fake call name are both «ماما».
      expect(find.text('ماما'), findsWidgets, reason: 'contact at $size');
      expect(
        find.text('طريقة الإرسال'),
        findsOneWidget,
        reason: 'method at $size',
      );
      expect(
        find.text('اسم المكالمة الوهمية'),
        findsOneWidget,
        reason: 'call name at $size',
      );
      expect(
        find.text('الصوت والاهتزاز'),
        findsOneWidget,
        reason: 'call sound at $size',
      );
      expect(
        find.text('التغييرات بتتحفظ أول بأول'),
        findsOneWidget,
        reason: 'footer at $size',
      );
      expect(
        find.byKey(SettingsScreen.addContactKey),
        findsOneWidget,
        reason: 'add button at $size',
      );

      // The sending method says that she presses send herself.
      await tester.ensureVisible(find.text('طريقة الإرسال'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'scroll at $size');

      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('settings: the name sheet fits with the keyboard open', (
    tester,
  ) async {
    await pumpScreen(tester, const Size(320, 480), keyboard: true);

    await tester.tap(find.byKey(SettingsScreen.nameRowKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byKey(SettingsScreen.nameFieldKey), 'سلمى');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(SettingsScreen.nameSaveKey));
    await tester.pumpAndSettle();
    expect(find.byKey(SettingsScreen.nameSaveKey), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings: the fake call name sheet fits with the keyboard', (
    tester,
  ) async {
    await pumpScreen(tester, const Size(320, 480), keyboard: true);

    await tester.ensureVisible(find.byKey(SettingsScreen.fakeCallNameRowKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SettingsScreen.fakeCallNameRowKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(SettingsScreen.fakeCallNameFieldKey),
      'أحمد',
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(SettingsScreen.fakeCallNameSaveKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(SettingsScreen.fakeCallNameSaveKey), findsOneWidget);
  });

  testWidgets('settings: she edits the fake call name', (tester) async {
    await pumpScreen(tester, const Size(360, 800));

    await tester.ensureVisible(find.byKey(SettingsScreen.fakeCallNameRowKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SettingsScreen.fakeCallNameRowKey));
    await tester.pumpAndSettle();

    // An empty name shows an error and stays in the sheet.
    await tester.enterText(
      find.byKey(SettingsScreen.fakeCallNameFieldKey),
      '  ',
    );
    await tester.tap(find.byKey(SettingsScreen.fakeCallNameSaveKey));
    await tester.pumpAndSettle();
    expect(find.text(FakeCallNameSheet.emptyError), findsOneWidget);

    await tester.enterText(
      find.byKey(SettingsScreen.fakeCallNameFieldKey),
      'أحمد',
    );
    await tester.tap(find.byKey(SettingsScreen.fakeCallNameSaveKey));
    await pumpAfterWrite(tester);

    expect(find.text('أحمد'), findsOneWidget);
    expect(find.byKey(SettingsScreen.fakeCallNameFieldKey), findsNothing);
  });

  testWidgets('settings: the three looks are offered', (tester) async {
    await pumpScreen(tester, const Size(320, 568));

    expect(find.text('المظهر'), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (final key in [
      SettingsScreen.themeLightKey,
      SettingsScreen.themeDarkKey,
      SettingsScreen.themeSystemKey,
    ]) {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      expect(find.byKey(key), findsOneWidget, reason: 'choice $key');
      expect(tester.takeException(), isNull, reason: 'choice $key');
    }

    expect(find.text('فاتح'), findsOneWidget);
    expect(find.text('داكن'), findsOneWidget);
    expect(find.text('زي الموبايل'), findsOneWidget);

    await tester.tap(find.byKey(SettingsScreen.themeDarkKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings: she turns the fake call sound off', (tester) async {
    await pumpScreen(tester, const Size(360, 800));

    final toggle = find.byKey(SettingsScreen.fakeCallSoundKey);
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.pump();

    expect(tester.widget<Switch>(toggle).value, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings: she edits her name', (tester) async {
    await pumpScreen(tester, const Size(360, 800));

    await tester.tap(find.byKey(SettingsScreen.nameRowKey));
    await tester.pumpAndSettle();

    // An empty name shows the same text as the onboarding page.
    await tester.enterText(find.byKey(SettingsScreen.nameFieldKey), '  ');
    await tester.tap(find.byKey(SettingsScreen.nameSaveKey));
    await tester.pumpAndSettle();
    expect(find.text('اكتبي اسمك الأول'), findsOneWidget);

    await tester.enterText(find.byKey(SettingsScreen.nameFieldKey), 'سلمى');
    await tester.tap(find.byKey(SettingsScreen.nameSaveKey));
    await pumpAfterWrite(tester);

    expect(find.text('سلمى'), findsOneWidget);
    expect(find.byKey(SettingsScreen.nameFieldKey), findsNothing);
    expect(find.text('فاطمة'), findsNothing);
  });

  testWidgets('settings: she adds a contact', (tester) async {
    await pumpScreen(tester, const Size(360, 800));

    await tester.ensureVisible(find.byKey(SettingsScreen.addContactKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SettingsScreen.addContactKey));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.first, 'أحمد');
    await tester.enterText(fields.last, '01111111111');
    await tester.tap(find.byKey(ContactFormDialog.saveKey));
    await pumpAfterWrite(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('ماما'), findsOneWidget);
    expect(find.text('٢ من ٣'), findsOneWidget);
  });

  testWidgets('settings: she deletes a contact while two are left', (
    tester,
  ) async {
    await tester.runAsync(
      () => contactsStore.upsert(
        const Contact(id: 'c2', name: 'أختي', phone: '01111111111'),
      ),
    );
    await pumpScreen(tester, const Size(800, 1280));

    await tester.ensureVisible(find.byKey(SettingsScreen.deleteKey('c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SettingsScreen.deleteKey('c1')));
    await pumpAfterWrite(tester);

    expect(find.text('ماما'), findsNothing);
    expect(find.text('أختي'), findsOneWidget);
    expect(find.text('١ من ٣'), findsOneWidget);
  });

  testWidgets('settings: the last contact stays', (tester) async {
    await pumpScreen(tester, const Size(360, 800));

    await tester.ensureVisible(find.byKey(SettingsScreen.deleteKey('c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SettingsScreen.deleteKey('c1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(SettingsScreen.lastContactText), findsOneWidget);
    expect(find.text('ماما'), findsOneWidget);
    expect(find.text('١ من ٣'), findsOneWidget);
  });
}
