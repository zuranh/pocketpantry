// All the rules of the app in one place, so they can be unit tested.
//
// My student ID is 202401891:
//   Rule A: last digit 1            → Soon threshold = 3 days
//   Rule B: second-to-last digit 9  → odd → sort by name (A–Z),
//           same name → fewest days left first
//   Rule C: 2+0+2+4+0+1+8+9+1 = 27, 27 % 3 = 0 → extra field = Price

import '../models/pantry_item.dart';

/// Rule A: an item is "Soon" when 0 to 3 days are left (both included).
const int soonThreshold = 3;

/// Currency shown after the price (Rule C).
const String currency = 'USD';

enum ItemStatus { expired, soon, ok }

/// Keeps only the calendar date (drops the hours and minutes).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// daysLeft = expiry date minus today, in calendar days.
///
/// UTC dates are used for the subtraction so a daylight-saving change
/// (a 23- or 25-hour day) cannot give a wrong number of days.
int daysLeft(DateTime expiry, DateTime today) {
  final e = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}

/// Status rule: < 0 → Expired, 0..threshold → Soon, above → OK.
ItemStatus statusFor(int days) {
  if (days < 0) return ItemStatus.expired;
  if (days <= soonThreshold) return ItemStatus.soon;
  return ItemStatus.ok;
}

String statusLabel(ItemStatus status) => switch (status) {
      ItemStatus.expired => 'Expired',
      ItemStatus.soon => 'Soon',
      ItemStatus.ok => 'OK',
    };

/// Text shown in the list, e.g. "in 3 days", "today", "2 days ago".
String daysText(int days) {
  if (days == 0) return 'today';
  if (days == 1) return 'in 1 day';
  if (days > 1) return 'in $days days';
  if (days == -1) return '1 day ago';
  return '${-days} days ago';
}

/// Rule B: sort by name A–Z (ignoring upper/lower case);
/// items with the same name: fewest days left first.
List<PantryItem> sortItems(List<PantryItem> items, DateTime today) {
  final sorted = List<PantryItem>.of(items);
  sorted.sort((a, b) {
    final byName =
        a.name.trim().toLowerCase().compareTo(b.name.trim().toLowerCase());
    if (byName != 0) return byName;
    return daysLeft(a.expiry, today).compareTo(daysLeft(b.expiry, today));
  });
  return sorted;
}

/// Price with two decimals and the currency, e.g. "3.50 USD".
String formatPrice(double price) => '${price.toStringAsFixed(2)} $currency';

/// Date as YYYY-MM-DD.
String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

// ---------------- Form validation ----------------

const int maxNameLength = 40;

String? validateName(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Name is required';
  if (text.length > maxNameLength) {
    return 'Name must be at most $maxNameLength characters';
  }
  return null;
}

/// Price must be a number >= 0 with at most two decimals.
/// A comma is accepted as decimal separator (e.g. "3,50").
String? validatePrice(String? value) {
  final text = (value ?? '').trim().replaceAll(',', '.');
  if (text.isEmpty) return 'Price is required';
  if (RegExp(r'^-\d+(\.\d+)?$').hasMatch(text)) {
    return 'Price cannot be negative';
  }
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) {
    return 'Enter a number, e.g. 3.50';
  }
  if (RegExp(r'\.\d{3,}$').hasMatch(text)) {
    return 'Use at most 2 decimals';
  }
  return null;
}

/// Call only after [validatePrice] returned null.
double parsePrice(String value) =>
    double.parse(value.trim().replaceAll(',', '.'));

/// The expiry date is required and cannot be in the past when adding.
/// (When editing, an item that already expired can keep its date.)
String? validateExpiry(DateTime? date, DateTime today,
    {required bool adding}) {
  if (date == null) return 'Choose an expiry date';
  if (adding && daysLeft(date, today) < 0) {
    return 'Expiry date cannot be in the past';
  }
  return null;
}
