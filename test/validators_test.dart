import 'package:flutter_test/flutter_test.dart';

import 'package:covoit_campus/utils/app_strings.dart';
import 'package:covoit_campus/utils/validators.dart';

/// Pure-Dart tests of the post-a-ride rules: they are kept out of the widgets
/// on purpose (PRD: no business logic in `build()`), so they run here without
/// a single pixel being drawn.
void main() {
  group('Validators.seats', () {
    test('rejects empty, zero and non-numeric input', () {
      expect(Validators.seats(null), AppStrings.errSeats);
      expect(Validators.seats(''), AppStrings.errSeats);
      expect(Validators.seats('  '), AppStrings.errSeats);
      expect(Validators.seats('0'), AppStrings.errSeats);
      expect(Validators.seats('two'), AppStrings.errSeats);
    });

    test('accepts any whole number >= 1', () {
      expect(Validators.seats('1'), isNull);
      expect(Validators.seats(' 4 '), isNull);
    });
  });

  group('Validators.price', () {
    test('rejects zero, negatives and text', () {
      expect(Validators.price(null), AppStrings.errPrice);
      expect(Validators.price('0'), AppStrings.errPrice);
      expect(Validators.price('-3'), AppStrings.errPrice);
      expect(Validators.price('free'), AppStrings.errPrice);
    });

    test('accepts integers and decimals', () {
      expect(Validators.price('5'), isNull);
      expect(Validators.price('7.5'), isNull);
    });
  });

  group('Validators.phone', () {
    test('requires +216 followed by exactly 8 digits', () {
      expect(Validators.phone(null), AppStrings.errPhone);
      expect(Validators.phone('20123456'), AppStrings.errPhone);
      expect(Validators.phone('+2162012345'), AppStrings.errPhone); // 7 digits
      expect(Validators.phone('+216201234567'), AppStrings.errPhone); // 9
      expect(Validators.phone('+216 20 123 456'), AppStrings.errPhone);
      expect(Validators.phone('+21620123456'), isNull);
    });
  });

  group('Validators.date', () {
    test('requires a parseable calendar day', () {
      expect(Validators.date(null), AppStrings.errDate);
      expect(Validators.date(''), AppStrings.errDate);
      expect(Validators.date('20/12/2026'), AppStrings.errDate);
      expect(Validators.date('2026-12-20'), isNull);
    });
  });

  group('Validators.time', () {
    test('requires HH:mm with a valid hour and minute', () {
      expect(Validators.time(null, '2099-01-01'), AppStrings.errTime);
      expect(Validators.time('', '2099-01-01'), AppStrings.errTime);
      expect(Validators.time('8h30', '2099-01-01'), AppStrings.errTime);
      expect(Validators.time('25:00', '2099-01-01'), AppStrings.errTime);
      expect(Validators.time('08:60', '2099-01-01'), AppStrings.errTime);
    });

    test('leaves an empty/invalid DATE to the date field', () {
      expect(Validators.time('08:30', ''), isNull);
      expect(Validators.time('08:30', 'not a day'), isNull);
      // ...while the date field itself reports the problem.
      expect(Validators.date(''), AppStrings.errDate);
    });

    test('rejects a departure that is already in the past', () {
      expect(Validators.time('08:30', '2000-01-01'), AppStrings.errDateInPast);
    });

    test('accepts a future date with any valid time', () {
      expect(Validators.time('08:30', '2099-01-01'), isNull);
      expect(Validators.time('23:59', '2099-12-31'), isNull);
    });
  });

  group('Validators.parseTime', () {
    test('turns HH:mm into a DateTime carrying today\'s date', () {
      final DateTime? parsed = Validators.parseTime(' 07:05 ');
      expect(parsed, isNotNull);
      expect(parsed!.hour, 7);
      expect(parsed.minute, 5);
      expect(Validators.parseTime('7:5'), isNull); // minute needs 2 digits
      expect(Validators.parseTime('noon'), isNull);
    });
  });

  group('Validators.notEmpty', () {
    test('returns the given message only for blank text', () {
      expect(Validators.notEmpty('  ', 'required'), 'required');
      expect(Validators.notEmpty(null, 'required'), 'required');
      expect(Validators.notEmpty('Msaken', 'required'), isNull);
    });
  });
}
