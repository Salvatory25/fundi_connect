import 'package:flutter_test/flutter_test.dart';
import 'package:fundi_connect/utils/validators.dart';

void main() {
  group('Validators Unit Tests', () {
    test('validateEmail - empty email returns error', () {
      final result = Validators.validateEmail('');
      expect(result, 'Email is required');
    });

    test('validateEmail - invalid email format returns error', () {
      final result = Validators.validateEmail('invalidemail');
      expect(result, 'Enter a valid email address');
    });

    test('validateEmail - valid email returns null', () {
      final result = Validators.validateEmail('user@example.com');
      expect(result, isNull);
    });

    test('validatePassword - empty password returns error', () {
      final result = Validators.validatePassword('');
      expect(result, 'Password is required');
    });

    test('validatePassword - short password returns error', () {
      final result = Validators.validatePassword('12345');
      expect(result, 'Password must be at least 6 characters');
    });

    test('validatePassword - valid password returns null', () {
      final result = Validators.validatePassword('password123');
      expect(result, isNull);
    });

    test('validateName - empty name returns error', () {
      final result = Validators.validateName('');
      expect(result, 'Name is required');
    });

    test('validateName - short name returns error', () {
      final result = Validators.validateName('A');
      expect(result, 'Name must be at least 2 characters');
    });

    test('validateName - valid name returns null', () {
      final result = Validators.validateName('John Doe');
      expect(result, isNull);
    });

    test('validatePhone - empty phone returns error', () {
      final result = Validators.validatePhone('');
      expect(result, 'Phone number is required');
    });

    test('validatePhone - non-digits phone returns error', () {
      final result = Validators.validatePhone('1234abc890');
      expect(result, 'Enter a valid phone number (10-15 digits)');
    });

    test('validatePhone - valid phone returns null', () {
      final result = Validators.validatePhone('0712345678');
      expect(result, isNull);
    });
  });
}
