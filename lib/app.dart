// ignore_for_file: deprecated_member_use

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
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back to the app is a good moment to restore from storage.
    if (state == AppLifecycleState.resumed) {
      widget.controller.restore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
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
      routerConfig: _router,
    );
  }
}
