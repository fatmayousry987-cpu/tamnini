// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../contacts/data/contacts_store.dart';
import '../../contacts/domain/contact.dart';
import '../../trip/application/trip_controller.dart';
import '../domain/escalation_message.dart';

enum _LocationStatus { loading, ready, unavailable }

/// The alert screen. It only prepares a message and opens the messages app.
class EscalationScreen extends StatefulWidget {
  const EscalationScreen({
    super.key,
    required this.controller,
    required this.contactsStore,
  });

  final TripController controller;
  final ContactsStore contactsStore;

  @override
  State<EscalationScreen> createState() => _EscalationScreenState();
}

class _EscalationScreenState extends State<EscalationScreen> {
  _LocationStatus _status = _LocationStatus.loading;
  double? _lat;
  double? _lng;
  String? _note;

  List<Contact> _contacts = const [];

  String get _message => EscalationMessage.build(lat: _lat, lng: _lng);

  @override
  void initState() {
    super.initState();
    _contacts = widget.contactsStore.loadAll();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _finishLocation();
        return;
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        ).timeout(const Duration(seconds: 8));
      } catch (_) {
        position = null;
      }

      position ??= await Geolocator.getLastKnownPosition();
      if (position == null) {
        _finishLocation();
        return;
      }

      if (!mounted) return;
      setState(() {
        _lat = position!.latitude;
        _lng = position.longitude;
        _status = _LocationStatus.ready;
      });
    } catch (_) {
      _finishLocation();
    }
  }

  void _finishLocation() {
    if (!mounted) return;
    setState(() => _status = _LocationStatus.unavailable);
  }

  String get _locationText {
    return switch (_status) {
      _LocationStatus.loading => 'جاري تحديد الموقع...',
      _LocationStatus.ready => 'الموقع جاهز',
      _LocationStatus.unavailable => 'الموقع مش متاح',
    };
  }

  Future<void> _openSms(Contact contact) async {
    final uri = SmsLink.build(contact.phone, _message);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    setState(() {
      _note = opened ? 'الرسالة جاهزة في الرسائل' : 'تعذر فتح الرسائل';
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _message));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ الرسالة')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        children: [
          Center(
            child: Container(
              width: 172.w,
              height: 172.w,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 118.w,
                  height: 118.w,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: 56.r,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ),
          AppGap(AppSpacing.xl),
          Text(
            'محتاجين نطمّن عليكي',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.title.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
          AppGap(AppSpacing.sm),
          Text(
            _locationText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              color: AppColors.textMuted,
            ),
          ),
          AppGap(AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _message,
                  style: TextStyle(
                    fontSize: AppText.body.sp,
                    color: AppColors.text,
                    height: 1.7,
                  ),
                ),
                AppGap(AppSpacing.md),
                const Divider(height: 1),
                AppGap(AppSpacing.md),
                if (_contacts.isEmpty)
                  Text(
                    'مفيش جهات اتصال محفوظة',
                    style: TextStyle(
                      fontSize: AppText.body.sp,
                      color: AppColors.textMuted,
                    ),
                  )
                else
                  for (final contact in _contacts)
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18.r,
                            backgroundColor: AppColors.surfaceTint,
                            child: Icon(
                              Icons.person_outline,
                              size: 20.r,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: AppSpacing.sm.w),
                          Expanded(
                            child: Text(
                              contact.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppText.body.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          SizedBox(width: AppSpacing.sm.w),
                          Flexible(
                            child: TextButton(
                              onPressed: () => _openSms(contact),
                              child: Text(
                                'افتحي رسالة لـ ${contact.name}',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: AppText.caption.sp),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          if (_note != null) ...[
            AppGap(AppSpacing.md),
            Center(
              child: AppPill(label: _note!, icon: Icons.mark_email_read_outlined),
            ),
          ],
          AppGap(AppSpacing.xl),
          AppPrimaryButton(label: 'نسخ الرسالة', onPressed: _copy),
          AppGap(AppSpacing.md),
          TextButton(
            onPressed: widget.controller.reset,
            child: Text(
              'إنهاء',
              style: TextStyle(fontSize: AppText.button.sp),
            ),
          ),
        ],
      ),
    );
  }
}
