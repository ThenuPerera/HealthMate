import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/core/utils/date_formatter.dart';
import 'package:healthmate/core/utils/validators.dart';

void main() {
  group('Validators.validateNonNegativeInt', () {
    test('accepts zero and positive integers', () {
      expect(Validators.validateNonNegativeInt('0', 'steps'), isNull);
      expect(Validators.validateNonNegativeInt('5000', 'steps'), isNull);
      expect(Validators.validateNonNegativeInt(' 250 ', 'calories'), isNull);
    });

    test('rejects empty or null values', () {
      expect(
        Validators.validateNonNegativeInt(null, 'steps'),
        'Please enter steps',
      );
      expect(
        Validators.validateNonNegativeInt('', 'steps'),
        'Please enter steps',
      );
      expect(
        Validators.validateNonNegativeInt('   ', 'calories'),
        'Please enter calories',
      );
    });

    test('rejects negative integers', () {
      expect(
        Validators.validateNonNegativeInt('-1', 'steps'),
        'Steps cannot be negative',
      );
      expect(
        Validators.validateNonNegativeInt('-500', 'water intake'),
        'Water intake cannot be negative',
      );
    });

    test('rejects decimals and non-numeric characters', () {
      expect(
        Validators.validateNonNegativeInt('12.5', 'steps'),
        'Please enter a valid whole number for steps',
      );
      expect(
        Validators.validateNonNegativeInt('abc', 'calories'),
        'Please enter a valid whole number for calories',
      );
    });
  });

  group('DateFormatter', () {
    test('formats and parses YYYY-MM-DD dates consistently', () {
      final date = DateTime(2026, 11, 28);
      final dbDate = DateFormatter.formatForDb(date);
      expect(dbDate, '2026-11-28');
      expect(DateFormatter.parseDbDate(dbDate), DateTime(2026, 11, 28));
      expect(DateFormatter.formatForDisplay(dbDate), 'Sat, 28 Nov 2026');
    });
  });
}
