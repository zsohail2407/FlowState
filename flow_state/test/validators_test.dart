import 'package:flow_state/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    test('accepts valid addresses', () {
      expect(Validators.email('a@b.com'), isNull);
      expect(Validators.email('  zoha.sohail@itu.edu.pk '), isNull);
    });

    test('rejects empty and malformed addresses', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
      expect(Validators.email('no-at-sign'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
      expect(Validators.email('a @b.com'), isNotNull);
    });
  });

  group('name', () {
    test('requires something', () {
      expect(Validators.name('Zoha'), isNull);
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('   '), isNotNull);
      expect(Validators.name(null), isNotNull);
    });
  });

  group('passwords', () {
    test('new password needs at least 8 characters', () {
      expect(Validators.newPassword('1234567'), isNotNull);
      expect(Validators.newPassword('12345678'), isNull);
      expect(Validators.newPassword(''), isNotNull);
    });

    test('existing password only needs to be non-empty', () {
      expect(Validators.existingPassword('x'), isNull);
      expect(Validators.existingPassword(''), isNotNull);
    });

    test('confirm password must match', () {
      expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
      expect(Validators.confirmPassword('abc12346', 'abc12345'), isNotNull);
      expect(Validators.confirmPassword('', 'abc12345'), isNotNull);
    });
  });
}
