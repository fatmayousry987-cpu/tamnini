// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../../shared/utils/arabic_digits.dart';
import '../../contacts/data/contacts_store.dart';
import '../../contacts/domain/contact.dart';
import '../../onboarding/presentation/contacts_screen.dart'
    show showContactForm;
import '../data/settings_store.dart';

/// The settings screen: her name, the trusted contacts, and how the app
/// opens WhatsApp or the messages app. Nothing here sends a message.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settingsStore,
    required this.contactsStore,
    this.persist = true,
  });

  final SettingsStore settingsStore;
  final ContactsStore contactsStore;

  /// Test seam: a widget test turns it off, because a Hive write that starts
  /// inside a widget test blocks `Hive.close`. The app keeps it on.
  final bool persist;

  static const Key nameRowKey = ValueKey<String>('settings-name-row');
  static const Key nameFieldKey = ValueKey<String>('settings-name-field');
  static const Key nameSaveKey = ValueKey<String>('settings-name-save');
  static const Key nameCancelKey = ValueKey<String>('settings-name-cancel');
  static const Key addContactKey = ValueKey<String>('settings-add-contact');
  static const Key fakeCallNameRowKey = ValueKey<String>(
    'settings-fake-call-name-row',
  );
  static const Key fakeCallNameFieldKey = ValueKey<String>(
    'settings-fake-call-name-field',
  );
  static const Key fakeCallNameSaveKey = ValueKey<String>(
    'settings-fake-call-name-save',
  );
  static const Key fakeCallNameCancelKey = ValueKey<String>(
    'settings-fake-call-name-cancel',
  );
  static const Key fakeCallSoundKey = ValueKey<String>(
    'settings-fake-call-sound',
  );

  /// The delete button of one contact.
  static Key deleteKey(String id) => ValueKey<String>('settings-delete-$id');

  /// The text of the last-contact rule.
  static const String lastContactText =
      'لازم يفضل عندك جهة اتصال واحدة على الأقل';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late String _name;
  late List<Contact> _contacts;
  late String _fakeCallName;
  late bool _fakeCallSound;

  @override
  void initState() {
    super.initState();
    _name = widget.settingsStore.userName;
    _contacts = widget.contactsStore.loadAll();
    _fakeCallName = widget.settingsStore.fakeCallName;
    _fakeCallSound = widget.settingsStore.fakeCallSound;
  }

  void _tell(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _editName() async {
    final name = await showNameSheet(context, initial: _name);
    if (name == null) return;

    // Show the new name at once; storage follows on its own.
    setState(() => _name = name);
    if (widget.persist) unawaited(widget.settingsStore.setUserName(name));
  }

  Future<void> _editFakeCallName() async {
    final name = await showFakeCallNameSheet(context, initial: _fakeCallName);
    if (name == null) return;

    setState(() => _fakeCallName = name);
    if (widget.persist) unawaited(widget.settingsStore.setFakeCallName(name));
  }

  Future<void> _setFakeCallSound(bool value) async {
    setState(() => _fakeCallSound = value);
    if (widget.persist) unawaited(widget.settingsStore.setFakeCallSound(value));
  }

  Future<void> _addContact() async {
    if (_contacts.length >= ContactsStore.maxContacts) {
      _tell('الحد الأقصى ٣ جهات');
      return;
    }
    final contact = await showContactForm(context);
    if (contact == null) return;

    final saved = Contact(
      id: contact.id,
      name: contact.name,
      // The store normalizes the number; the row shows the typed one here.
      phone: contact.phone,
    );
    setState(() => _contacts = [..._contacts, saved]);
    if (widget.persist) unawaited(widget.contactsStore.upsert(contact));
  }

  Future<void> _editContact(Contact contact) async {
    final changed = await showContactForm(context, existing: contact);
    if (changed == null) return;

    setState(() {
      _contacts = [
        for (final item in _contacts) item.id == changed.id ? changed : item,
      ];
    });
    if (widget.persist) unawaited(widget.contactsStore.upsert(changed));
  }

  void _deleteContact(Contact contact) {
    // The alert needs someone to reach, so one contact stays.
    if (_contacts.length <= 1) {
      _tell(SettingsScreen.lastContactText);
      return;
    }
    setState(() {
      _contacts = [
        for (final item in _contacts)
          if (item.id != contact.id) item,
      ];
    });
    if (widget.persist) unawaited(widget.contactsStore.remove(contact.id));
  }

  @override
  Widget build(BuildContext context) {
    final isFull = _contacts.length >= ContactsStore.maxContacts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        leading: IconButton(
          tooltip: 'رجوع',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: ResponsivePage(
        topPadding: AppSpacing.md.h,
        children: [
          Text(
            'خلي طمنيني على موبايلك',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.body.sp,
              color: AppColors.textMuted,
            ),
          ),
          AppGap(AppSpacing.lg),
          AppCard(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg.w,
              vertical: AppSpacing.sm.h,
            ),
            child: InkWell(
              key: SettingsScreen.nameRowKey,
              onTap: _editName,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اسمك',
                            style: TextStyle(
                              fontSize: AppText.subtitle.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          Text(
                            'بيظهر في الرسالة اللي بتوصل لأهلك',
                            style: TextStyle(
                              fontSize: AppText.caption.sp,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    AppPill(label: _name.isEmpty ? 'اكتبي اسمك' : _name),
                  ],
                ),
              ),
            ),
          ),
          AppGap(AppSpacing.md),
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
                    Text(
                      '${arabicDigits(_contacts.length.toString())} من '
                      '${arabicDigits(ContactsStore.maxContacts.toString())}',
                      style: TextStyle(
                        fontSize: AppText.caption.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                AppGap(AppSpacing.xs),
                Text(
                  'اضغطي على جهة عشان تعدليها.',
                  style: TextStyle(
                    fontSize: AppText.caption.sp,
                    color: AppColors.textMuted,
                  ),
                ),
                for (final contact in _contacts) ...[
                  Divider(height: AppSpacing.md.h * 2),
                  _ContactRow(
                    contact: contact,
                    onTap: () => _editContact(contact),
                    onDelete: () => _deleteContact(contact),
                  ),
                ],
                AppGap(AppSpacing.sm),
                AppSecondaryButton(
                  key: SettingsScreen.addContactKey,
                  label: '+ إضافة جهة اتصال',
                  onPressed: isFull ? null : _addContact,
                ),
              ],
            ),
          ),
          AppGap(AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'طريقة الإرسال',
                  style: TextStyle(
                    fontSize: AppText.subtitle.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                AppGap(AppSpacing.xs),
                Text(
                  'طمّنيني بيفتح واتساب لو فيه نت، أو تطبيق الرسائل لو مفيش نت. '
                  'انتي اللي بتدوسي إرسال بنفسك.',
                  style: TextStyle(
                    fontSize: AppText.body.sp,
                    color: AppColors.textMuted,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          AppGap(AppSpacing.md),
          AppCard(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg.w,
              vertical: AppSpacing.xs.h,
            ),
            child: Column(
              children: [
                InkWell(
                  key: SettingsScreen.fakeCallNameRowKey,
                  onTap: _editFakeCallName,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'اسم المكالمة الوهمية',
                                style: TextStyle(
                                  fontSize: AppText.subtitle.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                ),
                              ),
                              Text(
                                'اللي هتظهر على الشاشة',
                                style: TextStyle(
                                  fontSize: AppText.caption.sp,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm.w),
                        AppPill(label: _fakeCallName),
                      ],
                    ),
                  ),
                ),
                Divider(height: AppSpacing.md.h * 2),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الصوت والاهتزاز',
                              style: TextStyle(
                                fontSize: AppText.subtitle.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                            Text(
                              'رنّة وهزّة المكالمة',
                              style: TextStyle(
                                fontSize: AppText.caption.sp,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        key: SettingsScreen.fakeCallSoundKey,
                        value: _fakeCallSound,
                        onChanged: _setFakeCallSound,
                        activeThumbColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AppGap(AppSpacing.lg),
          Text(
            'التغييرات بتتحفظ أول بأول',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// One saved contact: edit on tap, delete with the trash button.
class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.contact,
    required this.onTap,
    required this.onDelete,
  });

  final Contact contact;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final letter = contact.name.trim().isEmpty
        ? '؟'
        : contact.name.trim().substring(0, 1);

    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 18.r,
            backgroundColor: AppColors.surfaceTint,
            child: Text(
              letter,
              style: TextStyle(
                fontSize: AppText.body.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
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
            key: SettingsScreen.deleteKey(contact.id),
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

/// Opens the name form in a bottom sheet that moves up with the keyboard, so
/// the field and both buttons stay reachable on every phone.
Future<String?> showNameSheet(BuildContext context, {required String initial}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => NameSheet(initial: initial),
  );
}

/// Opens the caller-name form in a bottom sheet, like the name form, so the
/// keyboard never clips it.
Future<String?> showFakeCallNameSheet(
  BuildContext context, {
  required String initial,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => FakeCallNameSheet(initial: initial),
  );
}

/// Asks for the caller name of the simulated call.
class FakeCallNameSheet extends StatefulWidget {
  const FakeCallNameSheet({super.key, required this.initial});

  final String initial;

  /// The error of an empty name.
  static const String emptyError = 'اكتبي اسم للمكالمة';

  @override
  State<FakeCallNameSheet> createState() => _FakeCallNameSheetState();
}

class _FakeCallNameSheetState extends State<FakeCallNameSheet> {
  late final TextEditingController _controller;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop(
      name.length > SettingsStore.fakeCallNameMaxLength
          ? name.substring(0, SettingsStore.fakeCallNameMaxLength)
          : name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.page.w,
          AppSpacing.lg.h,
          AppSpacing.page.w,
          AppSpacing.lg.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'اسم المكالمة الوهمية',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppText.subtitle.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            AppGap(AppSpacing.lg),
            TextField(
              key: SettingsScreen.fakeCallNameFieldKey,
              controller: _controller,
              autofocus: true,
              maxLength: SettingsStore.fakeCallNameMaxLength,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'الاسم',
                hintText: 'ماما',
                errorText: _showError ? FakeCallNameSheet.emptyError : null,
              ),
            ),
            AppGap(AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: SettingsScreen.fakeCallNameCancelKey,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
                SizedBox(width: AppSpacing.sm.w),
                FilledButton(
                  key: SettingsScreen.fakeCallNameSaveKey,
                  onPressed: _save,
                  child: const Text('حفظ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for her name. The same rule as the onboarding page: it is not empty.
class NameSheet extends StatefulWidget {
  const NameSheet({super.key, required this.initial});

  final String initial;

  @override
  State<NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<NameSheet> {
  late final TextEditingController _controller;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    // The sheet sits above the keyboard, and its body scrolls when the space
    // left is small.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.page.w,
          AppSpacing.lg.h,
          AppSpacing.page.w,
          AppSpacing.lg.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'اسمك',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppText.subtitle.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            AppGap(AppSpacing.lg),
            TextField(
              key: SettingsScreen.nameFieldKey,
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'الاسم',
                hintText: 'اكتبي اسمك هنا',
                errorText: _showError ? 'اكتبي اسمك الأول' : null,
              ),
            ),
            AppGap(AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: SettingsScreen.nameCancelKey,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
                SizedBox(width: AppSpacing.sm.w),
                FilledButton(
                  key: SettingsScreen.nameSaveKey,
                  onPressed: _save,
                  child: const Text('حفظ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
