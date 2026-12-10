// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'features/notifications/data/local_notification_scheduler.dart';
import 'features/notifications/domain/notification_scheduler.dart';

class TamanniApp extends StatelessWidget {
  const TamanniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFCF3F1),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC23A5E)),
      ),
      home: const _DebugHome(),
    );
  }
}

// TODO(step5): remove this debug hook with the real start screen.
class _DebugHome extends StatefulWidget {
  const _DebugHome();

  @override
  State<_DebugHome> createState() => _DebugHomeState();
}

class _DebugHomeState extends State<_DebugHome> {
  late final NotificationScheduler _scheduler;

  @override
  void initState() {
    super.initState();
    _scheduler = LocalNotificationScheduler();
    _scheduler.init();
  }

  Future<void> _run(Future<void> Function() action) async {
    final allowed = await _scheduler.requestPermissions();
    if (allowed) {
      await action();
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          allowed ? 'الإشعارات مسموحة' : 'الإشعارات مرفوضة، فعّليها من الإعدادات',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('طمّنيني'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _run(_scheduler.showNow),
              child: const Text('اختبار فوري'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _run(
                () => _scheduler.scheduleArrivalCheck(
                  DateTime.now().toUtc().add(
                    const Duration(seconds: AppConfig.demoTripSeconds),
                  ),
                ),
              ),
              child: const Text('اختبار بعد ٣٠ ثانية'),
            ),
          ],
        ),
      ),
    );
  }
}
