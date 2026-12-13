// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../../shared/utils/arabic_digits.dart';
import '../../contacts/data/contacts_store.dart';
import '../../contacts/domain/contact.dart';
import '../../contacts/domain/phone_normalizer.dart';
import '../../settings/data/settings_store.dart';

/// Onboarding last page: up to three trusted contacts, typed by her.
///
/// The app does not read the phone book, so there is no contacts permission.
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({
    super.key,
    required this.contactsStore,
    required this.settingsStore,
  });

  final ContactsStore contactsStore;
  final SettingsStore settingsStore;

  static const Key addKey = ValueKey<String>('contacts-add');
  static const Key saveKey = ValueKey<String>('contacts-save');

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  late List<Contact> _contacts;

  /// True after she pressed save with no contact.
  bool _saveError = false;

  @override
  void initState() {
    super.initState();
    _contacts = widget.contactsStore.loadAll();
  }

  void _reload() {
    setState(() {
      _contacts = widget.contactsStore.loadAll();
      _saveError = false;
    });
  }

  Future<void> _add() async {
    final contact = await showContactForm(context);
    if (contact == null) return;

    try {
      await widget.contactsStore.upsert(contact);
    } on StateError {
      if (!mounted) return;
      _tell('الحد الأقصى ٣ جهات');
    }
    if (!mounted) return;
    _reload();
  }

  Future<void> _edit(Contact contact) async {
    final changed = await showContactForm(context, existing: contact);
    if (changed == null) return;
    await widget.contactsStore.upsert(changed);
    if (!mounted) return;
    _reload();
  }

  Future<void> _delete(String id) async {
    await widget.contactsStore.remove(id);
    if (!mounted) return;
    _reload();
  }

  void _tell(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _finish() async {
    // The alert needs someone to reach, so one contact is the minimum.
    if (_contacts.isEmpty) {
      setState(() => _saveError = true);
      return;
    }
    await widget.settingsStore.setOnboardingDone(true);
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final isFull = _contacts.length >= ContactsStore.maxContacts;

    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        topPadding: AppSpacing.xl.h,
        children: [
          Icon(
            Icons.wb_sunny_outlined,
            size: 30.r,
            color: context.colors.secondary,
          ),
          AppGap(AppSpacing.sm),
          Text(
            'جهات الاتصال',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.title.sp,
              fontWeight: FontWeight.w900,
              color: context.colors.primary,
            ),
          ),
          AppGap(AppSpacing.xs),
          Text(
            'حددي اللي تطمنيهم عليك، واكتبي أرقامهم بإيدك',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.body.sp,
              color: context.colors.textMuted,
              height: 1.6,
            ),
          ),
          AppGap(AppSpacing.lg),
          AppCard(
            child: _contacts.isEmpty
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md.h),
                    child: Text(
                      'لسه مفيش جهات. اضغطي «إضافة جهة اتصال» تحت.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppText.body.sp,
                        color: context.colors.textMuted,
                        height: 1.6,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (
                        var index = 0;
                        index < _contacts.length;
                        index++
                      ) ...[
                        if (index > 0) const Divider(height: 1),
                        _ContactRow(
                          contact: _contacts[index],
                          onEdit: () => _edit(_contacts[index]),
                          onDelete: () => _delete(_contacts[index].id),
                        ),
                      ],
                    ],
                  ),
          ),
          AppGap(AppSpacing.md),
          AppSecondaryButton(
            key: ContactsScreen.addKey,
            label: '+ إضافة جهة اتصال',
            onPressed: isFull ? null : _add,
          ),
          AppGap(AppSpacing.sm),
          Text(
            '${arabicDigits(_contacts.length.toString())} من '
            '${arabicDigits(ContactsStore.maxContacts.toString())}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              color: context.colors.textMuted,
            ),
          ),
          AppGap(AppSpacing.lg),
          if (_saveError) ...[
            Text(
              'ضيفي جهة اتصال واحدة على الأقل',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppText.body.sp,
                fontWeight: FontWeight.w600,
                color: context.colors.error,
              ),
            ),
            AppGap(AppSpacing.sm),
          ],
          AppPrimaryButton(
            key: ContactsScreen.saveKey,
            label: 'حفظ',
            onPressed: _finish,
          ),
          AppGap(AppSpacing.sm),
          Text(
            'التطبيق مش بيقرا جهات الاتصال اللي على موبايلك.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppText.caption.sp,
              color: context.colors.textMuted,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// One saved contact: first letter, name, phone. Tap the row to edit it.
class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.contact,
    required this.onEdit,
    required this.onDelete,
  });

  final Contact contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final letter = contact.name.trim().isEmpty
        ? '؟'
        : contact.name.trim().substring(0, 1);

    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20.r,
              backgroundColor: context.colors.surfaceTint,
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: AppText.subtitle.sp,
                  fontWeight: FontWeight.w700,
                  color: context.colors.primary,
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
                      fontSize: AppText.subtitle.sp,
                      fontWeight: FontWeight.w700,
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
      ),
    );
  }
}

/// Opens the contact form in a bottom sheet that moves up with the keyboard,
/// so the fields and both buttons stay reachable on every phone.
Future<Contact?> showContactForm(BuildContext context, {Contact? existing}) {
  return showModalBottomSheet<Contact>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => ContactFormDialog(existing: existing),
  );
}

/// Asks for a name and an Egyptian mobile number.
class ContactFormDialog extends StatefulWidget {
  const ContactFormDialog({super.key, this.existing});

  /// Null for a new contact.
  final Contact? existing;

  static const Key saveKey = ValueKey<String>('contact-form-save');
  static const Key cancelKey = ValueKey<String>('contact-form-cancel');

  @override
  State<ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<ContactFormDialog> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  String? _nameError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _phone = TextEditingController(text: widget.existing?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final phone = _phone.text.trim();

    setState(() {
      _nameError = name.isEmpty ? 'اكتبي الاسم' : null;
      _phoneError = PhoneNormalizer.isValidEgyptian(phone)
          ? null
          : 'اكتبي رقم موبايل مصري، زي ${arabicDigits('01012345678')}';
    });
    if (_nameError != null || _phoneError != null) return;

    final old = widget.existing;
    Navigator.of(context).pop(
      Contact(
        id: old?.id ?? 'c${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        phone: phone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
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
              editing ? 'تعديل جهة الاتصال' : 'جهة اتصال جديدة',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppText.subtitle.sp,
                fontWeight: FontWeight.w700,
                color: context.colors.text,
              ),
            ),
            AppGap(AppSpacing.lg),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'الاسم',
                errorText: _nameError,
              ),
            ),
            AppGap(AppSpacing.sm),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: 'رقم الموبايل',
                hintText: '01xxxxxxxxx',
                errorText: _phoneError,
                errorMaxLines: 2,
              ),
            ),
            AppGap(AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: ContactFormDialog.cancelKey,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
                SizedBox(width: AppSpacing.sm.w),
                FilledButton(
                  key: ContactFormDialog.saveKey,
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
