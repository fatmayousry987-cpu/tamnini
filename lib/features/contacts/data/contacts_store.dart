import 'package:hive/hive.dart';

import '../domain/contact.dart';
import '../domain/phone_normalizer.dart';

/// Reads and writes the emergency contacts. Max 3.
class ContactsStore {
  ContactsStore(this._box);

  static const int maxContacts = 3;

  final Box<dynamic> _box;

  /// All valid contacts. Broken entries are skipped.
  List<Contact> loadAll() {
    final contacts = <Contact>[];
    for (final value in _box.values) {
      try {
        if (value is Map) {
          contacts.add(Contact.fromMap(value));
        }
      } on FormatException {
        continue;
      }
    }
    return contacts;
  }

  /// Adds or updates one contact. The phone is normalized first.
  Future<void> upsert(Contact c) async {
    final isNew = _box.get(c.id) == null;
    if (isNew && _box.length >= maxContacts) {
      throw StateError('Only $maxContacts contacts are allowed');
    }
    final saved = Contact(
      id: c.id,
      name: c.name,
      phone: PhoneNormalizer.normalize(c.phone),
    );
    await _box.put(c.id, saved.toMap());
  }

  /// Removes the contact with [id].
  Future<void> remove(String id) async {
    await _box.delete(id);
  }
}
