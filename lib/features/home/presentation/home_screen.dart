// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../contacts/data/contacts_store.dart';
import '../../contacts/domain/contact.dart';
import '../../settings/data/settings_store.dart';
import '../../trip/application/trip_controller.dart';

/// The start screen. Contacts, demo mode and the start button.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.contactsStore,
    required this.settingsStore,
  });

  final TripController controller;
  final ContactsStore contactsStore;
  final SettingsStore settingsStore;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Contact> _contacts;
  late bool _demoMode;

  @override
  void initState() {
    super.initState();
    _contacts = widget.contactsStore.loadAll();
    _demoMode = widget.settingsStore.demoMode;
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الحد الأقصى ٣ جهات')),
      );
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

  @override
  Widget build(BuildContext context) {
    final isFull = _contacts.length >= ContactsStore.maxContacts;

    return Scaffold(
      body: ResponsivePage(
        centerVertically: true,
        topPadding: AppSpacing.xxl.h,
        children: [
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
            'رايحة فين؟ طفّي أهلك',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: AppText.body.sp, color: AppColors.textMuted),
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
          AppPrimaryButton(
            label: 'ابدئي المشوار',
            onPressed: widget.controller.startTrip,
          ),
          AppGap(AppSpacing.md),
          Text(
            'هيبدأ عداد ٢٠ دقيقة، ولو مش واصلة في الوقت هنفتحلك شاشة التنبيه',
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
            child: Icon(Icons.person_outline, size: 20.r, color: AppColors.primary),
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
      content: Column(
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
