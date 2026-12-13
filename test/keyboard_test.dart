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
import 'package:tamnini/features/onboarding/presentation/onboarding_screen.dart';
import 'package:tamnini/features/settings/data/settings_store.dart';
import 'package:tamnini/features/settings/presentation/settings_screen.dart';

// A very short window, as on a small phone with a big keyboard open.
const List<Size> _sizes = [
  Size(320, 480),
  Size(360, 800),
  Size(800, 1280),
];

/// The room the keyboard takes in the tests.
const double _keyboard = 300;

void main() {
  late Directory tempDir;
  late ContactsStore contactsStore;
  late SettingsStore settingsStore;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('keyboard_test');
    await HiveBoxes.initForTest(tempDir.path);
    settingsStore = SettingsStore(HiveBoxes.settingsBox);
    contactsStore = ContactsStore(HiveBoxes.contactsBox);
    await contactsStore.upsert(
      const Contact(id: 'c1', name: 'ماما', phone: '01000000000'),
    );
  });

  tearDown(() async {
    await Hive.close();
    tempDir.deleteSync(recursive: true);
  });

  /// Pumps [screen] on [size] with the keyboard open.
  Future<void> pumpWithKeyboard(
    WidgetTester tester,
    Widget screen,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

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
    await tester.pumpAndSettle();
  }

  Widget contactsScreen() => ContactsScreen(
    contactsStore: contactsStore,
    settingsStore: settingsStore,
  );

  testWidgets('keyboard: the contacts form fits a small phone', (tester) async {
    for (final size in _sizes) {
      await pumpWithKeyboard(tester, contactsScreen(), size);

      // Open the form while the keyboard is up.
      await tester.ensureVisible(find.byKey(ContactsScreen.addKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ContactsScreen.addKey));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'form open at $size');

      // Both fields and both buttons are in the form.
      expect(find.text('الاسم'), findsOneWidget, reason: 'name at $size');
      expect(find.text('رقم الموبايل'), findsOneWidget, reason: 'phone at $size');
      expect(
        find.byKey(ContactFormDialog.cancelKey),
        findsOneWidget,
        reason: 'cancel at $size',
      );
      expect(
        find.byKey(ContactFormDialog.saveKey),
        findsOneWidget,
        reason: 'save at $size',
      );

      // The save button can be scrolled into view.
      await tester.ensureVisible(find.byKey(ContactFormDialog.saveKey));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'scroll at $size');

      // The error text grows the form without clipping it.
      await tester.tap(find.byKey(ContactFormDialog.saveKey));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'errors at $size');
      expect(find.text('اكتبي الاسم'), findsOneWidget, reason: 'error at $size');

      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('keyboard: the settings name sheet fits a small phone', (
    tester,
  ) async {
    await pumpWithKeyboard(
      tester,
      SettingsScreen(
        settingsStore: settingsStore,
        contactsStore: contactsStore,
        persist: false,
      ),
      const Size(320, 480),
    );

    await tester.ensureVisible(find.byKey(SettingsScreen.nameRowKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SettingsScreen.nameRowKey));
    await tester.pumpAndSettle();

    // A bottom sheet scrolls; a dialog with a fixed column overflowed here.
    expect(tester.takeException(), isNull);
    expect(find.byKey(SettingsScreen.nameFieldKey), findsOneWidget);

    await tester.enterText(find.byKey(SettingsScreen.nameFieldKey), 'سلمى');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(SettingsScreen.nameSaveKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // An empty name shows the error and stays in the sheet.
    await tester.enterText(find.byKey(SettingsScreen.nameFieldKey), '  ');
    await tester.tap(find.byKey(SettingsScreen.nameSaveKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('اكتبي اسمك الأول'), findsOneWidget);
  });

  testWidgets('keyboard: the edit form fits a small phone', (tester) async {
    await pumpWithKeyboard(tester, contactsScreen(), const Size(320, 480));

    await tester.ensureVisible(find.text('ماما'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ماما'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('تعديل جهة الاتصال'), findsOneWidget);

    await tester.ensureVisible(find.byKey(ContactFormDialog.saveKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard: the onboarding name page fits a small phone', (
    tester,
  ) async {
    await pumpWithKeyboard(
      tester,
      OnboardingScreen(settingsStore: settingsStore),
      const Size(320, 568),
    );

    await tester.tap(find.byKey(OnboardingScreen.nextKey));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('name-field')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('name-field')), 'فاطمة');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
