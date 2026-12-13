// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../contacts/data/contacts_store.dart';
import '../../contacts/domain/contact.dart';
import '../../notifications/domain/notification_scheduler.dart';
import '../../settings/data/settings_store.dart';
import '../../trip/application/trip_controller.dart';

/// The start screen. Contacts, the trip length, demo mode and start.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.contactsStore,
    required this.settingsStore,
    required this.notifications,
  });

  final TripController controller;
  final ContactsStore contactsStore;
  final SettingsStore settingsStore;
  final NotificationScheduler notifications;

  /// The duration picker block, for layout tests.
  static const Key durationPickerKey = ValueKey('duration-picker');

  /// The gear that opens the settings screen.
  static const Key settingsKey = ValueKey('home-settings');

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Quick choices of the design, in minutes.
  static const List<int> _choices = [10, 20, 30, 40];

  /// Step of the plus and minus buttons, in minutes.
  static const int _step = 5;

  static const int _minMinutes = 5;
  static const int _maxMinutes = 60;

  late List<Contact> _contacts;
  late bool _demoMode;
  late int _tripMinutes;

  @override
  void initState() {
    super.initState();
    _contacts = widget.contactsStore.loadAll();
    _demoMode = widget.settingsStore.demoMode;
    _tripMinutes = widget.settingsStore.tripMinutes;
  }

  void _reload() {
    setState(() => _contacts = widget.contactsStore.loadAll());
  }

  Future<void> _addContact() async {
    final contact = await showDialog<Contact>(
      context: context,
      builder: (context) => const _AddContactDialog(),
    );
    if (contact == null) return;

    try {
      await widget.contactsStore.upsert(contact);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('الحد الأقصى ٣ جهات')));
    }
    if (!mounted) return;
    _reload();
  }

  Future<void> _deleteContact(String id) async {
    await widget.contactsStore.remove(id);
    if (!mounted) return;
    _reload();
  }

  Future<void> _setDemoMode(bool value) async {
    await widget.settingsStore.setDemoMode(value);
    if (!mounted) return;
    setState(() => _demoMode = value);
  }

  Future<void> _setTripMinutes(int minutes) async {
    final value = minutes.clamp(_minMinutes, _maxMinutes).toInt();
    if (value == _tripMinutes) return;
    await widget.settingsStore.setTripMinutes(value);
    if (!mounted) return;
    setState(() => _tripMinutes = value);
  }

  /// Asks for the permissions once, then starts the trip.
  Future<void> _startTrip() async {
    // Location is only for the message link. It never blocks the start.
    unawaited(_requestLocationPermission());
    final notificationsAllowed = await _requestNotifications();
    if (!mounted) return;

    await widget.controller.startTrip(
      duration: Duration(minutes: _tripMinutes),
    );
    if (!mounted) return;

    if (!notificationsAllowed) {
      await _showNotificationsDialog();
    }
  }

  Future<bool> _requestNotifications() async {
    try {
      return await widget.notifications.requestPermissions();
    } catch (error) {
      debugPrint('Notification permission request failed: $error');
      return true;
    }
  }

  Future<void> _requestLocationPermission() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        debugPrint('Location permission: $permission');
      }
    } catch (error) {
      debugPrint('Location permission request failed: $error');
    }
  }

  Future<void> _showNotificationsDialog() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: const Text(
          'من غير الإشعارات مش هننبهك لما الوقت يخلص. فعّليها من إعدادات الموبايل.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              unawaited(Geolocator.openAppSettings());
            },
            child: const Text('فتح الإعدادات'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('كمّلي من غير إشعارات'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFull = _contacts.length >= ContactsStore.maxContacts;

    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        topPadding: AppSpacing.xxl.h,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              key: HomeScreen.settingsKey,
              tooltip: 'الإعدادات',
              onPressed: () => context.go('/settings'),
              icon: const Icon(Icons.settings_outlined),
              iconSize: 24.r,
              color: AppColors.textMuted,
            ),
          ),
          Icon(Icons.wb_sunny_outlined, size: 30.r, color: AppColors.secondary),
          AppGap(AppSpacing.md),
          Text(
            'طمّنيني',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 42.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              height: 1.1,
            ),
          ),
          Center(
            child: Container(
              width: 96.w,
              height: 3.h,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          AppGap(AppSpacing.md),
          Text(
            'رايحة فين؟ طمني أهلك',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.body.sp,
              color: AppColors.textMuted,
            ),
          ),
          AppGap(AppSpacing.xl),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'جهات الاتصال',
                        style: TextStyle(
                          fontSize: AppText.subtitle.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    if (!isFull)
                      IconButton(
                        tooltip: 'ضيفي جهة اتصال',
                        onPressed: _addContact,
                        icon: const Icon(Icons.add_circle_outline),
                        color: AppColors.primary,
                        iconSize: 24.r,
                      ),
                  ],
                ),
                if (_contacts.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
                    child: Text(
                      'ضيفي جهة اتصال الأول',
                      style: TextStyle(
                        fontSize: AppText.body.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                for (final contact in _contacts)
                  _ContactRow(
                    contact: contact,
                    onDelete: () => _deleteContact(contact.id),
                  ),
                if (isFull)
                  Padding(
                    padding: EdgeInsets.only(top: AppSpacing.sm.h),
                    child: Text(
                      'الحد الأقصى ٣ جهات',
                      style: TextStyle(
                        fontSize: AppText.caption.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          AppGap(AppSpacing.lg),
          Text(
            'مدة المشوار',
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          AppGap(AppSpacing.sm),
          KeyedSubtree(
            key: HomeScreen.durationPickerKey,
            child: _DurationPicker(
              minutes: _tripMinutes,
              demoMode: _demoMode,
              choices: _choices,
              onChanged: (value) => unawaited(_setTripMinutes(value)),
            ),
          ),
          AppGap(AppSpacing.md),
          AppCard(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg.w,
              vertical: AppSpacing.xs.h,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'وضع العرض (٣٠ ثانية)',
                    style: TextStyle(
                      fontSize: AppText.body.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                ),
                Switch(
                  value: _demoMode,
                  onChanged: _setDemoMode,
                  activeThumbColor: AppColors.primary,
                ),
              ],
            ),
          ),
          AppGap(AppSpacing.xl),
          AppPrimaryButton(label: 'ابدئي المشوار', onPressed: _startTrip),
          AppGap(AppSpacing.md),
          Text(
            _demoMode
                ? 'هيبدأ عداد ٣٠ ثانية، ولو موصلتيش في الوقت هنفتحلك شاشة '
                      'التنبيه'
                : 'هيبدأ عداد ${_arabicNumber(_tripMinutes)} دقيقة، ولو موصلتيش '
                      'في الوقت هنفتحلك شاشة التنبيه',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Minus, the chosen minutes, plus, then the quick choices of the design.
class _DurationPicker extends StatelessWidget {
  const _DurationPicker({
    required this.minutes,
    required this.demoMode,
    required this.choices,
    required this.onChanged,
  });

  final int minutes;
  final bool demoMode;
  final List<int> choices;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (demoMode) {
      return AppCard(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
        child: Text(
          'وضع العرض: ٣٠ ثانية',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.body.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md.w,
            vertical: AppSpacing.md.h,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _RoundButton(
                    icon: Icons.remove,
                    tooltip: 'قلّلي الوقت',
                    onPressed: () =>
                        onChanged(minutes - _HomeScreenState._step),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _arabicNumber(minutes),
                        style: TextStyle(
                          fontSize: 40.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                  _RoundButton(
                    icon: Icons.add,
                    tooltip: 'زوّدي الوقت',
                    onPressed: () =>
                        onChanged(minutes + _HomeScreenState._step),
                  ),
                ],
              ),
              AppGap(AppSpacing.xs),
              Text(
                'دقيقة',
                style: TextStyle(
                  fontSize: AppText.caption.sp,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        AppGap(AppSpacing.sm),
        Row(
          children: [
            for (final choice in choices)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
                  child: _ChoiceChip(
                    minutes: choice,
                    selected: choice == minutes,
                    onPressed: () => onChanged(choice),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A round pink button with an icon.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 22.r),
      color: AppColors.primary,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surfaceTint,
        minimumSize: Size(44.r, 44.r),
      ),
    );
  }
}

/// One quick choice of the trip length.
class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.minutes,
    required this.selected,
    required this.onPressed,
  });

  final int minutes;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: selected ? AppColors.primary : AppColors.surfaceTint,
        foregroundColor: selected ? AppColors.onPrimary : AppColors.primaryDark,
        minimumSize: Size(48.w, 40.h),
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
        shape: const StadiumBorder(),
      ),
      child: Text(
        _arabicNumber(minutes),
        style: TextStyle(
          fontSize: AppText.body.sp,
          fontWeight: FontWeight.w700,
          color: selected ? AppColors.onPrimary : AppColors.primaryDark,
        ),
      ),
    );
  }
}

/// A number with Arabic-Indic digits.
String _arabicNumber(int value) {
  const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  final buffer = StringBuffer();
  for (final char in value.toString().split('')) {
    final index = western.indexOf(char);
    buffer.write(index == -1 ? char : arabic[index]);
  }
  return buffer.toString();
}

/// One contact line: name, phone, and a delete button.
class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact, required this.onDelete});

  final Contact contact;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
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
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppText.body.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  contact.phone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'حذف',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            iconSize: 22.r,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

/// Asks for a name and a phone number.
class _AddContactDialog extends StatefulWidget {
  const _AddContactDialog();

  @override
  State<_AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends State<_AddContactDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(
      Contact(
        id: 'c${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        phone: phone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('جهة اتصال جديدة'),
      // Scrolls when the keyboard leaves little space.
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'الاسم'),
            ),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: 'رقم الموبايل',
                errorText: _invalid ? 'اكتبي الاسم والرقم' : null,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _save, child: const Text('حفظ')),
      ],
    );
  }
}
