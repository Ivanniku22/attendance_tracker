/// Strips the time of day, keeping only the calendar day (at midnight).
DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

/// Turns a date into text like "2026-12-08", for saving in the database.
String toDateKey(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Turns text like "2026-12-08" back into a date (at midnight).
DateTime fromDateKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}