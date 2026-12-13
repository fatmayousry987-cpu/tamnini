// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/time/clock.dart';
import 'core/widgets/app_frame.dart';
import 'features/contacts/data/contacts_store.dart';
import 'features/notifications/domain/notification_scheduler.dart';
import 'features/settings/data/settings_store.dart';
import 'features/trip/application/trip_controller.dart';
import 'features/trip/domain/trip_clock.dart';

class TamanniApp extends StatefulWidget {
  const TamanniApp({
    super.key,
    required this.controller,
    required this.contactsStore,
    required this.settingsStore,
    required this.notifications,
    this.clock = const SystemClock(),
  });

  final TripController controller;
  final ContactsStore contactsStore;
  final SettingsStore settingsStore;
  final NotificationScheduler notifications;
  final Clock clock;

  @override
  State<TamanniApp> createState() => _TamanniAppState();
}

class _TamanniAppState extends State<TamanniApp> with WidgetsBindingObserver {
  late final GoRouter _router;

  /// Runs on every screen, so the end of the trip shows even during a call.
  Timer? _dueTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = createRouter(
      controller: widget.controller,
      contactsStore: widget.contactsStore,
      settingsStore: widget.settingsStore,
      notifications: widget.notifications,
      clock: widget.clock,
    );
    _dueTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _checkDue(),
    );
  }

  @override
  void dispose() {
    _dueTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  /// The app level check. It reads `endsAt` from the state, not a counter, so
  /// the arrival check happens on any screen, including the fake call.
  void _checkDue() {
    if (!isActiveTripDue(widget.controller.state, widget.clock.nowUtc())) {
      return;
    }
    unawaited(widget.controller.onDue());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back to the app is a good moment to restore from storage.
    if (state == AppLifecycleState.resumed) {
      widget.controller.restore();
    }
  }

  /// The stored choice, as Material app mode.
  ThemeMode get _themeMode => switch (widget.settingsStore.themeMode) {
    SettingsStore.themeDark => ThemeMode.dark,
    SettingsStore.themeSystem => ThemeMode.system,
    _ => ThemeMode.light,
  };

  @override
  Widget build(BuildContext context) {
    // The settings store tells the app when the look changes, so the new
    // theme shows with no restart.
    return ListenableBuilder(
      listenable: widget.settingsStore,
      builder: (context, _) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // The frame caps the width, sets ScreenUtil to the capped box,
        // clamps the text scale, and sets RTL for the whole app.
        builder: (context, child) =>
            AppFrame(child: child ?? const SizedBox.shrink()),
        theme: buildAppTheme(),
        darkTheme: buildAppTheme(brightness: Brightness.dark),
        themeMode: _themeMode,
        routerConfig: _router,
      ),
    );
  }
}
