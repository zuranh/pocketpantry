import 'package:flutter_test/flutter_test.dart';
import 'package:pocketpantry/logic/rules.dart';
import 'package:pocketpantry/models/pantry_item.dart';

PantryItem item(String name, DateTime expiry, {String id = ''}) => PantryItem(
      id: id.isEmpty ? '$name-${expiry.toIso8601String()}' : id,
      name: name,
      expiry: expiry,
      price: 1,
    );

void main() {
  final today = DateTime(2026, 12, 2);
  DateTime plus(int days) => DateTime(2026, 12, 2 + days);

  group('Status rule (threshold = $soonThreshold days)', () {
    test('my threshold is 3 days (last digit of 202401891 is 1)', () {
      expect(soonThreshold, 3);
    });

    test('-1 day → Expired', () {
      expect(statusFor(-1), ItemStatus.expired);
    });

    test('0 days (today) → Soon', () {
      expect(statusFor(0), ItemStatus.soon);
    });

    test('3 days (threshold) → Soon', () {
      expect(statusFor(soonThreshold), ItemStatus.soon);
    });

    test('4 days (threshold + 1) → OK', () {
      expect(statusFor(soonThreshold + 1), ItemStatus.ok);
    });

    test('daysLeft counts calendar days, ignoring the time of day', () {
      final lateToday = DateTime(2026, 12, 2, 23, 59);
      expect(daysLeft(plus(-1), lateToday), -1);
      expect(daysLeft(plus(0), lateToday), 0);
      expect(daysLeft(plus(3), lateToday), 3);
      expect(daysLeft(plus(4), lateToday), 4);
      // across a month and a year boundary
      expect(daysLeft(DateTime(2027, 1, 1), today), 30);
    });

    test('labels and days text', () {
      expect(statusLabel(ItemStatus.expired), 'Expired');
      expect(statusLabel(ItemStatus.soon), 'Soon');
      expect(statusLabel(ItemStatus.ok), 'OK');
      expect(daysText(3), 'in 3 days');
      expect(daysText(1), 'in 1 day');
      expect(daysText(0), 'today');
      expect(daysText(-1), '1 day ago');
      expect(daysText(-2), '2 days ago');
    });
  });

  group('Sort rule (by name, same name → fewest days left first)', () {
    test('sorts A–Z ignoring upper/lower case', () {
      final sorted = sortItems([
        item('Milk', plus(5)),
        item('apple', plus(2)),
        item('Bread', plus(10)),
      ], today);
      expect(sorted.map((e) => e.name), ['apple', 'Bread', 'Milk']);
    });

    test('tie-break: same name → fewest days left first', () {
      final sorted = sortItems([
        item('Milk', plus(5), id: 'milk5'),
        item('Yogurt', plus(1), id: 'yog'),
        item('Milk', plus(-2), id: 'milk-2'),
        item('milk', plus(1), id: 'milk1'),
      ], today);
      expect(sorted.map((e) => e.id), ['milk-2', 'milk1', 'milk5', 'yog']);
    });

    test('does not change the original list', () {
      final original = [item('B', plus(1)), item('A', plus(1))];
      sortItems(original, today);
      expect(original.first.name, 'B');
    });
  });

  group('Price (extra field, Rule C)', () {
    test('shown with two decimals and the currency', () {
      expect(formatPrice(3.5), '3.50 USD');
      expect(formatPrice(0), '0.00 USD');
    });

    test('validation', () {
      expect(validatePrice('3.50'), isNull);
      expect(validatePrice('0'), isNull);
      expect(validatePrice('3,5'), isNull);
      expect(validatePrice(''), 'Price is required');
      expect(validatePrice('-1'), 'Price cannot be negative');
      expect(validatePrice('abc'), 'Enter a number, e.g. 3.50');
      expect(validatePrice('1.234'), 'Use at most 2 decimals');
      expect(parsePrice('3,5'), 3.5);
    });
  });

  group('Form validation', () {
    test('name is required and at most 40 characters', () {
      expect(validateName(''), 'Name is required');
      expect(validateName('   '), 'Name is required');
      expect(validateName('a' * 40), isNull);
      expect(validateName('a' * 41), 'Name must be at most 40 characters');
    });

    test('expiry date: required, not in the past when adding', () {
      expect(validateExpiry(null, today, adding: true), 'Choose an expiry date');
      expect(validateExpiry(plus(-1), today, adding: true),
          'Expiry date cannot be in the past');
      expect(validateExpiry(plus(0), today, adding: true), isNull);
      // an item that already expired can still be edited
      expect(validateExpiry(plus(-1), today, adding: false), isNull);
    });
  });
}
