import 'package:material_ui/material_ui.dart';

import 'validators.dart';

/// Thin wrappers around the Material date / time pickers.
///
/// They return the chosen value as DISPLAY TEXT (`yyyy-MM-dd` / `HH:mm`, the
/// exact format the form stores) or `null` when the user cancels — so the
/// calling screen only has to `setState` with the result.

/// Opens the date picker for [current] (`yyyy-MM-dd`, may be empty) and
/// returns the picked day in the same format, or `null` on cancellation.
Future<String?> pickDate(BuildContext context, String current) async {
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime initial = DateTime.tryParse(current.trim()) ?? today;

  final DateTime? picked = await showDatePicker(
    context: context,
    // `initialDate` must sit inside [firstDate, lastDate] — clamped to today
    // so reopening after a "past" value can never trip the assertion.
    initialDate: initial.isBefore(today) ? today : initial,
    firstDate: today,
    lastDate: today.add(const Duration(days: 365)),
  );
  if (picked == null) return null; // cancelled -> keep the current text

  final String day = picked.day.toString().padLeft(2, '0');
  final String month = picked.month.toString().padLeft(2, '0');
  return '${picked.year}-$month-$day';
}

/// Opens the time picker for [current] (`HH:mm`, may be empty) and returns
/// the picked time in the same format, or `null` on cancellation.
Future<String?> pickTime(BuildContext context, String current) async {
  final DateTime? parsed = Validators.parseTime(current);

  final TimeOfDay? picked = await showTimePicker(
    context: context,
    initialTime: parsed == null
        ? TimeOfDay.now()
        : TimeOfDay(hour: parsed.hour, minute: parsed.minute),
  );
  if (picked == null) return null; // cancelled -> keep the current text

  final String hour = picked.hour.toString().padLeft(2, '0');
  final String minute = picked.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
