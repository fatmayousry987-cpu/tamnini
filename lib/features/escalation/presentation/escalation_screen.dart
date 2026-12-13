// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../contacts/data/contacts_store.dart';
import '../../contacts/domain/contact.dart';
import '../../settings/data/settings_store.dart';
import '../../trip/application/trip_controller.dart';
import '../data/internet_check.dart';
import '../domain/escalation_message.dart';
import 'message_ready_screen.dart';

enum _LocationStatus { loading, ready, unavailable }

/// The alert screen. It only prepares a message and opens WhatsApp or the
/// messages app. The app never sends anything by itself.
class EscalationScreen extends StatefulWidget {
  const EscalationScreen({
    super.key,
    required this.controller,
    required this.contactsStore,
    required this.settingsStore,
    this.internetCheck = const SocketInternetCheck(),
    this.launchLink = _launchExternal,
  });

  final TripController controller;
  final ContactsStore contactsStore;
  final SettingsStore settingsStore;

  /// Tests pass a fake here.
  final InternetCheck internetCheck;

  /// Opens a link. Tests pass a fake that reports success.
  final Future<bool> Function(Uri uri) launchLink;

  static Future<bool> _launchExternal(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  State<EscalationScreen> createState() => _EscalationScreenState();
}

class _EscalationScreenState extends State<EscalationScreen> {
  _LocationStatus _status = _LocationStatus.loading;
  double? _lat;
  double? _lng;
  String? _note;

  /// Null while the check runs.
  bool? _online;

  List<Contact> _contacts = const [];

  /// Set when one contact got the ready message, so the next screen can show.
  Contact? _readyContact;
  SendChannel? _readyChannel;

  String get _name => widget.settingsStore.userName;

  String get _message =>
      EscalationMessage.build(name: _name, lat: _lat, lng: _lng);

  String get _shortMessage =>
      EscalationMessage.buildShort(name: _name, lat: _lat, lng: _lng);

  @override
  void initState() {
    super.initState();
    _contacts = widget.contactsStore.loadAll();
    _loadLocation();
    _checkInternet();
  }

  Future<void> _checkInternet() async {
    if (mounted) setState(() => _online = null);
    final online = await widget.internetCheck.isOnline();
    if (!mounted) return;
    setState(() => _online = online);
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

  bool get _whatsappPreferred =>
      preferredChannel(online: _online ?? false) == SendChannel.whatsapp;

  Future<bool> _launch(Uri uri) => widget.launchLink(uri);

  /// Tries the app link first, then the web link. Shows nothing on failure here.
  Future<bool> _openWhatsApp(Contact contact) async {
    if (await _launch(WhatsAppLink.buildApp(contact.phone, _message))) {
      return true;
    }
    return _launch(WhatsAppLink.build(contact.phone, _message));
  }

  /// Opens the app for [contact]. On success the ready screen shows instead.
  Future<void> _openChannel(Contact contact, SendChannel channel) async {
    final bool opened;
    switch (channel) {
      case SendChannel.whatsapp:
        opened = await _openWhatsApp(contact);
      case SendChannel.sms:
        opened = await _launch(SmsLink.build(contact.phone, _shortMessage));
    }
    if (!mounted) return;
    setState(() {
      if (opened) {
        _readyContact = contact;
        _readyChannel = channel;
        _note = null;
      } else {
        _readyContact = null;
        _readyChannel = null;
        _note = channel == SendChannel.whatsapp
            ? 'واتساب مش متاح على الموبايل ده'
            : 'تعذر فتح الرسائل';
      }
    });
  }

  /// The ready screen for the contact that just got the message.
  Widget _readyScreen(Contact contact, SendChannel channel) {
    return MessageReadyScreen(
      contact: contact,
      channel: channel,
      message: channel == SendChannel.whatsapp ? _message : _shortMessage,
      onOpenAgain: () => _openChannel(contact, channel),
      onHome: widget.controller.reset,
    );
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _message));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تم نسخ الرسالة')));
  }

  String get _internetText {
    if (_online == null) return 'بنشوف النت...';
    return _online! ? 'فيه نت' : 'مفيش نت: الـ SMS بيشتغل من غير نت';
  }

  @override
  Widget build(BuildContext context) {
    final readyContact = _readyContact;
    final readyChannel = _readyChannel;
    if (readyContact != null && readyChannel != null) {
      return _readyScreen(readyContact, readyChannel);
    }

    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        children: [
          Center(
            child: Container(
              width: 172.w,
              height: 172.w,
              decoration: BoxDecoration(
                color: context.colors.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 118.w,
                  height: 118.w,
                  decoration: BoxDecoration(
                    color: context.colors.success,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: 56.r,
                    color: context.colors.onPrimary,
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
              color: context.colors.text,
            ),
          ),
          AppGap(AppSpacing.sm),
          Text(
            _locationText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              color: context.colors.textMuted,
            ),
          ),
          AppGap(AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  _internetText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    color: context.colors.textMuted,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.xs.w),
              TextButton(
                onPressed: _checkInternet,
                style: TextButton.styleFrom(
                  minimumSize: Size(0, 36.h),
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'تحديث',
                  style: TextStyle(fontSize: AppText.caption.sp),
                ),
              ),
            ],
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
                    color: context.colors.text,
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
                      color: context.colors.textMuted,
                    ),
                  )
                else
                  for (final contact in _contacts)
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
                      child: _ContactRow(
                        contact: contact,
                        whatsappPreferred: _whatsappPreferred,
                        onWhatsApp: () =>
                            _openChannel(contact, SendChannel.whatsapp),
                        onSms: () => _openChannel(contact, SendChannel.sms),
                      ),
                    ),
              ],
            ),
          ),
          if (_note != null) ...[
            AppGap(AppSpacing.md),
            Center(
              child: AppPill(
                label: _note!,
                icon: Icons.mark_email_read_outlined,
              ),
            ),
          ],
          AppGap(AppSpacing.xl),
          AppPrimaryButton(label: 'نسخ الرسالة', onPressed: _copy),
          AppGap(AppSpacing.md),
          TextButton(
            onPressed: widget.controller.reset,
            child: Text('إنهاء', style: TextStyle(fontSize: AppText.button.sp)),
          ),
        ],
      ),
    );
  }
}

/// One contact with the two channels. Both buttons always work.
class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.contact,
    required this.whatsappPreferred,
    required this.onWhatsApp,
    required this.onSms,
  });

  final Contact contact;
  final bool whatsappPreferred;
  final VoidCallback onWhatsApp;
  final VoidCallback onSms;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16.r,
              backgroundColor: context.colors.surfaceTint,
              child: Icon(
                Icons.person_outline,
                size: 18.r,
                color: context.colors.primary,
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
                  color: context.colors.text,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xs.h),
        Row(
          children: [
            Expanded(
              child: _ChannelButton(
                label: 'واتساب',
                icon: Icons.chat_outlined,
                filled: whatsappPreferred,
                onPressed: onWhatsApp,
              ),
            ),
            SizedBox(width: AppSpacing.sm.w),
            Expanded(
              child: _ChannelButton(
                label: 'رسالة SMS',
                icon: Icons.sms_outlined,
                filled: !whatsappPreferred,
                onPressed: onSms,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChannelButton extends StatelessWidget {
  const _ChannelButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.symmetric(
      horizontal: AppSpacing.sm.w,
      vertical: AppSpacing.sm.h,
    );
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16.r),
        SizedBox(width: AppSpacing.xs.w),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    if (filled) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: padding,
          minimumSize: Size(0, 40.h),
        ),
        child: child,
      );
    }

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: padding,
        minimumSize: Size(0, 40.h),
      ),
      child: child,
    );
  }
}
