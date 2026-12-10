import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:tamnini/core/storage/hive_boxes.dart';
import 'package:tamnini/features/contacts/data/contacts_store.dart';
import 'package:tamnini/features/contacts/domain/contact.dart';

void main() {
  late Directory dir;
  late ContactsStore store;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('contacts_store_test');
    await HiveBoxes.initForTest(dir.path);
    store = ContactsStore(HiveBoxes.contactsBox);
  });

  tearDown(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });

  Contact contact(String id, {String phone = '01012345678'}) {
    return Contact(id: id, name: 'اسم $id', phone: phone);
  }

  test('contacts: fourth contact throws StateError', () async {
    await store.upsert(contact('a'));
    await store.upsert(contact('b'));
    await store.upsert(contact('c'));

    await expectLater(store.upsert(contact('d')), throwsStateError);
    expect(store.loadAll().length, 3);
  });

  test('contacts: updating an existing contact at the limit is allowed',
      () async {
    await store.upsert(contact('a'));
    await store.upsert(contact('b'));
    await store.upsert(contact('c'));

    await store.upsert(
      Contact(id: 'a', name: 'اسم جديد', phone: '+201012345678'),
    );

    final saved = store.loadAll().firstWhere((c) => c.id == 'a');
    expect(saved.name, 'اسم جديد');
    expect(store.loadAll().length, 3);
  });

  test('contacts: broken entry is skipped', () async {
    await store.upsert(contact('a'));
    await HiveBoxes.contactsBox.put('bad1', 'not a map');
    await HiveBoxes.contactsBox.put('bad2', {'id': 'x', 'name': 'no phone'});
    await HiveBoxes.contactsBox.put('bad3', {'id': 1, 'name': 'n', 'phone': 'p'});

    final all = store.loadAll();

    expect(all, hasLength(1));
    expect(all.single.id, 'a');
  });

  test('contacts: phone is normalized on save', () async {
    await store.upsert(contact('a', phone: '010 1234-5678'));

    expect(store.loadAll().single.phone, '+201012345678');
  });

  test('contacts: remove deletes one contact', () async {
    await store.upsert(contact('a'));
    await store.remove('a');

    expect(store.loadAll(), isEmpty);
  });
}
