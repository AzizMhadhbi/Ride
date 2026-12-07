/// Small, stateless helpers that turn raw data into display text.
///
/// Using a class with static methods (instead of free functions) keeps the
/// import obvious: `Formatters.time(...)` reads well inside `build()`.
class Formatters {
  Formatters._(); // static-only class.

  /// Short weekday names, index 0 = Monday (`DateTime.weekday` starts at 1).
  static const List<String> _weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  /// Short month names, index 0 = January (`DateTime.month` starts at 1).
  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// `"07:30"` — always two digits so times line up in the list.
  static String time(DateTime value) {
    final String hour = value.hour.toString().padLeft(2, '0');
    final String minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// `"Mon 7 Dec"` — absolute date used in the detail screen.
  static String date(DateTime value) {
    return '${_weekdays[value.weekday - 1]} ${value.day} ${_months[value.month - 1]}';
  }

  /// `"Today"`, `"Tomorrow"` or [date]; used on the ride cards.
  static String relativeDate(DateTime value) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime other = DateTime(value.year, value.month, value.day);
    final int difference = other.difference(today).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    return date(value);
  }

  /// `10` -> `"10 TND"`, `7.5` -> `"7.5 TND"` (no useless `.0`).
  static String price(double amount) {
    final bool isWhole = amount == amount.roundToDouble();
    return isWhole ? '${amount.round()} TND' : '${amount.toStringAsFixed(1)} TND';
  }

  /// `"3 seats"` / `"1 seat"` with correct English plural.
  static String seats(int count) =>
      count == 1 ? '1 seat' : '$count seats';

  /// `"4.8"` — ratings are always shown with one decimal.
  static String rating(double value) => value.toStringAsFixed(1);

  /// Turns `"+21620123456"` into `"21620123456"`.
  ///
  /// `wa.me/<number>` and `sms:`/`tel:` behave slightly differently about the
  /// leading `+`, so the caller normalises first with this helper.
  static String digitsOnly(String phone) {
    final String trimmed = phone.trim();
    return trimmed.startsWith('+') ? trimmed.substring(1) : trimmed;
  }
}
