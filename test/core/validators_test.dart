import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty and blank input', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email('   '), 'Email is required');
    });

    test('rejects malformed addresses', () {
      for (final bad in ['plain', 'a@b', 'a b@c.com', '@c.com']) {
        expect(Validators.email(bad), 'Enter a valid email address', reason: bad);
      }
    });

    test('accepts a valid address, ignoring surrounding spaces', () {
      expect(Validators.email('merchant@parallax.test'), isNull);
      expect(Validators.email('  merchant@parallax.test '), isNull);
    });
  });

  group('Validators.password', () {
    test('requires a value', () {
      expect(Validators.password(null), 'Password is required');
      expect(Validators.password(''), 'Password is required');
    });

    test('requires at least 6 characters', () {
      expect(Validators.password('abc12'), 'Password must be at least 6 characters');
      expect(Validators.password('abc123'), isNull);
    });
  });
}