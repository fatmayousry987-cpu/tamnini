// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../contacts/data/contacts_store.dart';
import '../../contacts/domain/contact.dart';
import '../../notifications/domain/notification_scheduler.dart';
import '../../onboarding/presentation/contacts_screen.dart'
    show showContactForm;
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

  /// The moon and sun button that changes the look.
  static const Key themeToggleKey = ValueKey('home-theme-toggle');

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

  /// Stops a double tap on the start button from starting twice.
  bool _starting = false;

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
    // The same bottom sheet as the contacts page, so it never overflows.
    final contact = await showContactForm(context);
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

  /// Asks first, so a slip of the finger does not remove a contact.
  Future<void> _confirmDelete(Contact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text('تحذفي ${contact.name} من جهات الاتصال؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.contactsStore.remove(contact.id);
    if (!mounted) return;
    _reload();
  }

  Future<void> _setDemoMode(bool value) async {
    await widget.settingsStore.setDemoMode(value);
    if (!mounted) return;
    setState(() => _demoMode = value);
  }

  /// Switches between the light and the dark look at once.
  Future<void> _toggleTheme() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await widget.settingsStore.setThemeMode(
      isDark ? SettingsStore.themeLight : SettingsStore.themeDark,
    );
  }

  Future<void> _setTripMinutes(int minutes) async {
    final value = minutes.clamp(_minMinutes, _maxMinutes).toInt();
    if (value == _tripMinutes) return;
    unawaited(HapticFeedback.selectionClick());
    await widget.settingsStore.setTripMinutes(value);
    if (!mounted) return;
    setState(() => _tripMinutes = value);
  }

  /// Asks for the permissions once, then starts the trip.
  Future<void> _startTrip() async {
    if (_starting) return;

    // The alert needs someone to reach, the same rule as the settings and the
    // onboarding screens.
    if (_contacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ضيفي جهة اتصال واحدة على الأقل')),
      );
      context.go('/contacts');
      return;
    }

    _starting = true;
    try {
      // Android drops a second permission dialog that comes at the same time,
      // so the two run one after the other.
      await _requestLocationPermission();
      final notificationsAllowed = await _requestNotifications();
      if (!mounted) return;

      await widget.controller.startTrip(
        duration: Duration(minutes: _tripMinutes),
      );
      if (!mounted) return;

      if (!notificationsAllowed) {
        await _showNotificationsDialog();
      }
    } finally {
      _starting = false;
    }
  }

  Future<bool> _requestNotifications() async {
    try {
      return await widget.notifications.requestPermissions();
    } catch (_) {
      // The trip starts even when the answer is unknown.
      return true;
    }
  }

  Future<void> _requestLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
    } catch (_) {
      // Location is only for the message link. The trip starts anyway.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        topPadding: AppSpacing.xl.h,
        children: [
          // In RTL the first child sits at the physical right edge, so the
          // look button is far from the gear and from the title.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                key: HomeScreen.themeToggleKey,
                tooltip: isDark ? 'المظهر الفاتح' : 'المظهر الداكن',
                onPressed: _toggleTheme,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) => RotationTransition(
                    turns: Tween<double>(
                      begin: 0.75,
                      end: 1,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    key: ValueKey(isDark),
                  ),
                ),
                iconSize: 24.r,
                color: context.colors.textMuted,
              ),
              IconButton(
                key: HomeScreen.settingsKey,
                tooltip: 'الإعدادات',
                onPressed: () => context.go('/settings'),
                icon: const Icon(Icons.settings_outlined),
                iconSize: 24.r,
                color: context.colors.textMuted,
              ),
            ],
          ),
          const _Hero(),
          AppGap(AppSpacing.xl),
          _ContactsCard(
            contacts: _contacts,
            isFull: isFull,
            onAdd: _addContact,
            onDelete: _confirmDelete,
          ),
          AppGap(AppSpacing.lg),
          _SectionLabel(icon: Icons.timer_outlined, text: 'مدة المشوار'),
          AppGap(AppSpacing.sm),
          KeyedSubtree(
            key: HomeScreen.durationPickerKey,
            child: _DurationPicker(
              minutes: _tripMinutes,
              demoMode: _demoMode,
              choices: _choices,
              minMinutes: _minMinutes,
              maxMinutes: _maxMinutes,
              step: _step,
              onChanged: (value) => unawaited(_setTripMinutes(value)),
            ),
          ),
          AppGap(AppSpacing.md),
          _DemoModeTile(value: _demoMode, onChanged: _setDemoMode),
          AppGap(AppSpacing.xl),
          AppPrimaryButton(label: 'ابدئي المشوار', onPressed: _startTrip),
          AppGap(AppSpacing.md),
          _HintLine(
            text: _demoMode
                ? 'هيبدأ عداد ٣٠ ثانية، ولو موصلتيش في الوقت هنفتحلك شاشة '
                      'التنبيه'
                : 'هيبدأ عداد ${_arabicNumber(_tripMinutes)} دقيقة، ولو موصلتيش '
                      'في الوقت هنفتحلك شاشة التنبيه',
          ),
        ],
      ),
    );
  }
}

/// The logo mark, the name and the tagline.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppGap(AppSpacing.md),
        Text(
          'طمّنيني',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 42.sp,
            fontWeight: FontWeight.w900,
            color: context.colors.primary,
            height: 1.1,
          ),
        ),
        AppGap(AppSpacing.xs),

        AppGap(AppSpacing.md),
        Text(
          'رايحة فين؟ طمني أهلك',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.body.sp,
            color: context.colors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// A small label above a block, with an icon.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18.r, color: context.colors.textMuted),
        SizedBox(width: AppSpacing.xs.w),
        Text(
          text,
          style: TextStyle(
            fontSize: AppText.caption.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// The contacts block: a counter, the rows, or a tappable empty state.
class _ContactsCard extends StatelessWidget {
  const _ContactsCard({
    required this.contacts,
    required this.isFull,
    required this.onAdd,
    required this.onDelete,
  });

  final List<Contact> contacts;
  final bool isFull;
  final VoidCallback onAdd;
  final ValueChanged<Contact> onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
                    color: context.colors.text,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm.w,
                  vertical: 2.h,
                ),
                decoration: BoxDecoration(
                  color: context.colors.surfaceTint,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${_arabicNumber(contacts.length)}/'
                  '${_arabicNumber(ContactsStore.maxContacts)}',
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colors.primaryDark,
                  ),
                ),
              ),
              if (!isFull)
                IconButton(
                  tooltip: 'ضيفي جهة اتصال',
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_circle_outline),
                  color: context.colors.primary,
                  iconSize: 26.r,
                ),
            ],
          ),
          if (contacts.isEmpty)
            _EmptyContacts(onTap: onAdd)
          else
            for (var i = 0; i < contacts.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  color: context.colors.textMuted.withOpacity(0.15),
                ),
              _ContactRow(
                contact: contacts[i],
                onDelete: () => onDelete(contacts[i]),
              ),
            ],
        ],
      ),
    );
  }
}

/// Shown when there is no contact yet. The whole block is tappable.
class _EmptyContacts extends StatelessWidget {
  const _EmptyContacts({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.sm.h),
      child: Material(
        color: context.colors.surfaceTint,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md.r),
            child: Row(
              children: [
                Icon(
                  Icons.person_add_alt_1_outlined,
                  size: 26.r,
                  color: context.colors.primary,
                ),
                SizedBox(width: AppSpacing.md.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ضيفي جهة اتصال الأول',
                        style: TextStyle(
                          fontSize: AppText.body.sp,
                          fontWeight: FontWeight.w700,
                          color: context.colors.text,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'هنجهزلك رسالة تبعتيها ليها لو متأكدتيش إنك وصلتي',
                        style: TextStyle(
                          fontSize: AppText.caption.sp,
                          color: context.colors.textMuted,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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
    required this.minMinutes,
    required this.maxMinutes,
    required this.step,
    required this.onChanged,
  });

  final int minutes;
  final bool demoMode;
  final List<int> choices;
  final int minMinutes;
  final int maxMinutes;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (demoMode) {
      return AppCard(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
        child: Text(
          'وضع التجربة: ٣٠ ثانية',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppText.body.sp,
            fontWeight: FontWeight.w600,
            color: context.colors.textMuted,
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
          // Minus on the left and plus on the right, like every stepper,
          // even though the page is RTL.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                _RoundButton(
                  icon: Icons.remove,
                  tooltip: 'قلّلي الوقت',
                  onPressed: minutes <= minMinutes
                      ? null
                      : () => onChanged(minutes - step),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.85,
                              end: 1,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: FittedBox(
                          key: ValueKey(minutes),
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _arabicNumber(minutes),
                            style: TextStyle(
                              fontSize: 44.sp,
                              fontWeight: FontWeight.w900,
                              color: context.colors.text,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        'دقيقة',
                        style: TextStyle(
                          fontSize: AppText.caption.sp,
                          color: context.colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                _RoundButton(
                  icon: Icons.add,
                  tooltip: 'زوّدي الوقت',
                  onPressed: minutes >= maxMinutes
                      ? null
                      : () => onChanged(minutes + step),
                ),
              ],
            ),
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

/// A round tinted button with an icon. Null `onPressed` disables it.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 24.r),
      color: context.colors.primary,
      disabledColor: context.colors.textMuted.withOpacity(0.4),
      style: IconButton.styleFrom(
        backgroundColor: context.colors.surfaceTint,
        minimumSize: Size(48.r, 48.r),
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
    final foreground = selected
        ? context.colors.onPrimary
        : context.colors.primaryDark;

    return Semantics(
      button: true,
      selected: selected,
      label: '${_arabicNumber(minutes)} دقيقة',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: 42.h,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: selected
                  ? context.colors.primary
                  : context.colors.surfaceTint,
              shape: const StadiumBorder(),
            ),
            child: Text(
              _arabicNumber(minutes),
              style: TextStyle(
                fontSize: AppText.body.sp,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The demo switch. Small and quiet, because it is not the main path.
class _DemoModeTile extends StatelessWidget {
  const _DemoModeTile({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg.w,
        vertical: AppSpacing.xs.h,
      ),
      child: Row(
        children: [
          Icon(
            Icons.science_outlined,
            size: 22.r,
            color: context.colors.textMuted,
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'وضع التجربة',
                  style: TextStyle(
                    fontSize: AppText.body.sp,
                    fontWeight: FontWeight.w600,
                    color: context.colors.text,
                  ),
                ),
                Text(
                  'عداد ٣٠ ثانية بس',
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: context.colors.primary,
          ),
        ],
      ),
    );
  }
}

/// The explanation line under the start button.
class _HintLine extends StatelessWidget {
  const _HintLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Icon(
            Icons.info_outline,
            size: 16.r,
            color: context.colors.textMuted,
          ),
        ),
        SizedBox(width: AppSpacing.sm.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              color: context.colors.textMuted,
              height: 1.6,
            ),
          ),
        ),
      ],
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
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.r,
            backgroundColor: context.colors.surfaceTint,
            child: Icon(
              Icons.person_outline,
              size: 22.r,
              color: context.colors.primary,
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
                    color: context.colors.text,
                  ),
                ),
                Text(
                  contact.phone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    color: context.colors.textMuted,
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
            color: context.colors.textMuted,
          ),
        ],
      ),
    );
  }
}
