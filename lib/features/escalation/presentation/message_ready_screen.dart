// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../contacts/domain/contact.dart';
import '../domain/escalation_message.dart';

/// Shown after WhatsApp or the messages app opened with the ready text.
///
/// The app never sends anything. This screen says that she presses send, and
/// it names the contact the message is for.
class MessageReadyScreen extends StatelessWidget {
  const MessageReadyScreen({
    super.key,
    required this.contact,
    required this.channel,
    required this.message,
    required this.onOpenAgain,
    required this.onBack,
    required this.onHome,
    this.isSos = false,
  });

  static const Key againKey = ValueKey<String>('message-ready-again');
  static const Key backKey = ValueKey<String>('message-ready-back');
  static const Key homeKey = ValueKey<String>('message-ready-home');

  final Contact contact;
  final SendChannel channel;

  /// The text the other app received.
  final String message;

  final VoidCallback onOpenAgain;

  /// Shows the contact list again, so another contact can get the message.
  final VoidCallback onBack;

  /// Ends the trip and goes home.
  final VoidCallback onHome;

  /// True when the alert came from the SOS button.
  final bool isSos;

  bool get _isWhatsApp => channel == SendChannel.whatsapp;

  String get title {
    final app = _isWhatsApp ? 'واتساب' : 'الرسائل';
    return isSos
        ? 'رسالة الاستغاثة جاهزة في $app'
        : 'الرسالة جاهزة في $app';
  }

  String get _appName => _isWhatsApp ? 'واتساب' : 'تطبيق الرسائل';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        children: [
          Center(
            child: Container(
              width: 132.w,
              height: 132.w,
              decoration: BoxDecoration(
                color: context.colors.surfaceTint,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.mark_email_read_outlined,
                  size: 56.r,
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
          AppGap(AppSpacing.xl),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.title.sp,
              fontWeight: FontWeight.w900,
              color: context.colors.text,
            ),
          ),
          AppGap(AppSpacing.sm),
          Text(
            isSos
                ? 'افتحي $_appName ودوسي إرسال بنفسك. حد محتاج يعرف إنك محتاجة '
                      'مساعدة.'
                : 'افتحي $_appName ودوسي إرسال بنفسك. إحنا مش بنبعت حاجة عنك.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.body.sp,
              color: context.colors.textMuted,
              height: 1.6,
            ),
          ),
          AppGap(AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'الرسالة لـ ${contact.name}',
                  style: TextStyle(
                    fontSize: AppText.subtitle.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
                AppGap(AppSpacing.xs),
                Text(
                  contact.phone,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    color: context.colors.textMuted,
                  ),
                ),
                AppGap(AppSpacing.md),
                const Divider(height: 1),
                AppGap(AppSpacing.md),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: AppText.body.sp,
                    color: context.colors.text,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
          AppGap(AppSpacing.xl),
          AppPrimaryButton(
            key: againKey,
            label: 'افتحي الرسالة تاني',
            onPressed: onOpenAgain,
          ),
          AppGap(AppSpacing.md),
          AppSecondaryButton(
            key: backKey,
            label: 'رجوع لجهات الاتصال',
            onPressed: onBack,
          ),
          AppGap(AppSpacing.md),
          AppSecondaryButton(
            key: homeKey,
            label: 'الرجوع للرئيسية',
            onPressed: onHome,
          ),
          AppGap(AppSpacing.sm),
          Center(
            child: AppPill(
              label: 'الرسالة جاهزة، والإرسال بإيدك',
              icon: Icons.touch_app_outlined,
            ),
          ),
        ],
      ),
    );
  }
}
