// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../notifications/domain/notification_scheduler.dart';

/// Explains the two permissions and asks for them. Nothing here blocks the app.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key, required this.notifications});

  final NotificationScheduler notifications;

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  /// Null until the user answers or the answer is known.
  bool? _notificationsOn;
  bool? _exactOn;
  bool? _locationOn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may change the permissions in the phone settings.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final location = await _readLocation();
    final exact = await _readExact();
    if (!mounted) return;
    setState(() {
      _locationOn = location;
      _exactOn = exact;
    });
  }

  /// Reads the alarm permission without asking for it again.
  Future<bool> _readExact() async {
    try {
      return await widget.notifications.canScheduleExactly();
    } catch (_) {
      return false;
    }
  }

  /// Reads the current location status without asking again.
  Future<bool> _readLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  Future<void> _askNotifications() async {
    var allowed = false;
    try {
      allowed = await widget.notifications.requestPermissions();
    } catch (error) {
      debugPrint('Notification permission request failed: $error');
      allowed = false;
    }
    if (!mounted) return;
    setState(() => _notificationsOn = allowed);
  }

  Future<void> _askExact() async {
    var allowed = false;
    try {
      allowed = await widget.notifications.requestExactAlarmPermission();
    } catch (error) {
      debugPrint('Exact alarm permission request failed: $error');
      allowed = false;
    }
    if (!mounted) return;
    setState(() => _exactOn = allowed);
  }

  Future<void> _askLocation() async {
    var allowed = false;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      allowed =
          permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (error) {
      debugPrint('Location permission request failed: $error');
      allowed = false;
    }
    if (!mounted) return;
    setState(() => _locationOn = allowed);
  }

  void _finish() {
    // Onboarding ends on the contacts screen.
    context.go('/contacts');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        children: [
          Center(
            child: Container(
              width: 148.r,
              height: 148.r,
              decoration: BoxDecoration(
                color: context.colors.surfaceTint,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.location_on_outlined,
                  size: 52.r,
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
          AppGap(AppSpacing.xl),
          Text(
            'محتاجين صلاحيات عشان نطمّنك',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.title.sp,
              fontWeight: FontWeight.w900,
              color: context.colors.text,
              height: 1.3,
            ),
          ),
          AppGap(AppSpacing.sm),
          Text(
            'كل صلاحية ليها سبب واضح، وتقدري تغيريها في أي وقت',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.body.sp,
              color: context.colors.textMuted,
              height: 1.6,
            ),
          ),
          AppGap(AppSpacing.xl),
          _PermissionCard(
            title: 'الإشعارات',
            body: 'عشان ننبهك لما وقت المشوار يخلص.',
            allowed: _notificationsOn,
            label: 'اسمحي بالإشعارات',
            onAsk: _askNotifications,
          ),
          AppGap(AppSpacing.md),
          _PermissionCard(
            title: 'التنبيه في وقته',
            body:
                'لو مش مسموح للتطبيق بالميعاد بالظبط، أندرويد ممكن يأخر تنبيه '
                'نهاية المشوار حوالي ٣٠ ثانية. الصلاحية دي بتخلي التنبيه يوصل '
                'في وقته.',
            allowed: _exactOn,
            label: 'اسمحي بالتنبيه في وقته',
            onAsk: _askExact,
          ),
          AppGap(AppSpacing.md),
          _PermissionCard(
            title: 'الموقع',
            body: 'عشان نحط مكانك في الرسالة. بنقرا الموقع مرة واحدة وقت التنبيه.',
            allowed: _locationOn,
            label: 'اسمحي بالموقع',
            onAsk: _askLocation,
          ),
          AppGap(AppSpacing.xl),
          AppPrimaryButton(label: 'التالي', onPressed: _finish),
          AppGap(AppSpacing.md),
          Text(
            'ممكن تظبطي الصلاحيات بعدين من إعدادات الموبايل',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              color: context.colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// One permission with its reason, its status, and its button.
class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.title,
    required this.body,
    required this.allowed,
    required this.label,
    required this.onAsk,
  });

  final String title;
  final String body;

  /// Null when the app does not know the answer yet.
  final bool? allowed;

  final String label;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final on = allowed == true;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: AppText.subtitle.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.xs.w),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm.w,
                  vertical: AppSpacing.xs.h,
                ),
                decoration: BoxDecoration(
                  color: on
                      ? context.colors.success.withValues(alpha: 0.15)
                      : context.colors.surfaceTint,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill.r),
                ),
                child: Text(
                  on ? 'اتفعّل' : 'لسه',
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    fontWeight: FontWeight.w700,
                    color: on
                        ? context.colors.success
                        : context.colors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          AppGap(AppSpacing.xs),
          Text(
            body,
            style: TextStyle(
              fontSize: AppText.body.sp,
              color: context.colors.textMuted,
              height: 1.6,
            ),
          ),
          AppGap(AppSpacing.md),
          AppSecondaryButton(label: label, onPressed: onAsk),
        ],
      ),
    );
  }
}
