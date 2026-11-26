import 'package:contact_app_task/models/contact.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Contact', () {
    test('converts to JSON and back without losing data', () {
      const Contact original = Contact(
        id: '1',
        name: 'Leo Messi',
        email: 'leo.messi@route.com',
        phone: '+201000000000',
        imagePath: '/tmp/photo.jpg',
      );

      final Contact copy = Contact.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.name, original.name);
      expect(copy.email, original.email);
      expect(copy.phone, original.phone);
      expect(copy.imagePath, original.imagePath);
    });

    test('imagePath is optional', () {
      const Contact contact = Contact(
        id: '2',
        name: 'No Photo',
        email: 'no.photo@route.com',
        phone: '+201111111111',
      );

      final Contact copy = Contact.fromJson(contact.toJson());

      expect(copy.imagePath, isNull);
    });
  });
}
