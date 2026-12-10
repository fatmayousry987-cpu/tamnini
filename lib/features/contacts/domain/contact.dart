/// One emergency contact. Plain immutable Dart class.
class Contact {
  const Contact({required this.id, required this.name, required this.phone});

  final String id;
  final String name;
  final String phone;

  /// Reads a contact from a stored Map. Throws [FormatException] on bad data.
  factory Contact.fromMap(Map<dynamic, dynamic> raw) {
    final id = raw['id'];
    final name = raw['name'];
    final phone = raw['phone'];

    if (id is! String || name is! String || phone is! String) {
      throw const FormatException('Contact needs a String id, name and phone');
    }

    return Contact(id: id, name: name, phone: phone);
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'phone': phone};
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Contact &&
            other.id == id &&
            other.name == name &&
            other.phone == phone;
  }

  @override
  int get hashCode => Object.hash(id, name, phone);

  @override
  String toString() => 'Contact(id: $id, name: $name, phone: $phone)';
}
