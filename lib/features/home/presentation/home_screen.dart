// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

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
      appBar: AppBar(title: const Text('طمّنيني')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'جهات الاتصال',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_contacts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('ضيفي جهة اتصال الأول'),
            ),
          for (final contact in _contacts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(contact.name),
              subtitle: Text(
                contact.phone,
                textDirection: TextDirection.ltr,
              ),
              trailing: IconButton(
                tooltip: 'حذف',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteContact(contact.id),
              ),
            ),
          if (isFull)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('الحد الأقصى ٣ جهات'),
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _addContact,
                icon: const Icon(Icons.add),
                label: const Text('ضيفي جهة اتصال'),
              ),
            ),
          const Divider(height: 32),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _demoMode,
            onChanged: _setDemoMode,
            title: const Text('وضع العرض (٣٠ ثانية)'),
          ),
          const Divider(height: 32),
          Text(
            'هيبدأ عداد ٢٠ دقيقة، ولو مش واصلة في الوقت هنفتحلك شاشة التنبيه',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: widget.controller.startTrip,
            child: const Text('ابدأ رحلة'),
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
