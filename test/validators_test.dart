import 'package:contact_app_task/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.name', () {
    test('accepts a normal name', () {
      expect(Validators.name('Leo Messi'), isNull);
    });

    test('rejects an empty name', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('   '), isNotNull);
      expect(Validators.name(null), isNotNull);
    });
  });

  group('Validators.email', () {
    test('accepts a normal email', () {
      expect(Validators.email('leo.messi@route.com'), isNull);
    });

    test('rejects an email without @ or domain', () {
      expect(Validators.email('leo.messi'), isNotNull);
      expect(Validators.email('leo@'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });
  });

  group('Validators.phone', () {
    test('accepts a normal phone number', () {
      expect(Validators.phone('+201000000000'), isNull);
    });

    test('rejects short or empty numbers', () {
      expect(Validators.phone('123'), isNotNull);
      expect(Validators.phone(''), isNotNull);
    });
  });
}
