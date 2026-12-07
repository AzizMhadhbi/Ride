import 'app_strings.dart';

/// Validation rules of the "Post a ride" form.
///
/// Static-only class, on purpose: PRD forbids business logic inside `build()`,
/// so every rule lives here as a plain function that only READS the text it is
/// given. No widget, no controller, no `BuildContext` — which also makes each
/// rule trivially unit-testable.
class Validators {
  Validators._();

  /// Shared "not empty" check used by the required text fields.
  static String? notEmpty(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  /// Seats must be a whole number >= 1.
  static String? seats(String? value) {
    final int? parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed < 1) return AppStrings.errSeats;
    return null;
  }

  /// Price must be a number strictly greater than 0.
  static String? price(String? value) {
    final double? parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) return AppStrings.errPrice;
    return null;
  }

  /// Phone must look like a Tunisian mobile number: `+216` + 8 digits.
  static String? phone(String? value) {
    final String raw = (value ?? '').trim();
    if (!RegExp(r'^\+216\d{8}$').hasMatch(raw)) return AppStrings.errPhone;
    return null;
  }

  /// The date field must contain a parseable calendar day (`yyyy-MM-dd`).
  static String? date(String? value) {
    final String raw = (value ?? '').trim();
    if (DateTime.tryParse(raw) == null) return AppStrings.errDate;
    return null;
  }

  /// The time field must contain `HH:mm` AND, together with [dateText], point
  /// to a moment still in the future. An empty or invalid date is left to the
  /// date field so exactly one error is ever shown per problem.
  static String? time(String? value, String dateText) {
    final DateTime? clock = parseTime((value ?? '').trim());
    if (clock == null) return AppStrings.errTime;

    final String date = dateText.trim();
    if (date.isEmpty) return null; // the date field reports its own error
    final DateTime? day = DateTime.tryParse(date);
    if (day == null) return null; // the date field reports its own error

    final DateTime departure =
        DateTime(day.year, day.month, day.day, clock.hour, clock.minute);
    return departure.isAfter(DateTime.now()) ? null : AppStrings.errDateInPast;
  }

  /// `HH:mm` -> a [DateTime] carrying TODAY's date and the given hour/minute,
  /// or `null` when the text is not a valid time of day.
  static DateTime? parseTime(String raw) {
    final Match? match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(raw.trim());
    if (match == null) return null;
    final int hour = int.parse(match.group(1)!);
    final int minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }
}
