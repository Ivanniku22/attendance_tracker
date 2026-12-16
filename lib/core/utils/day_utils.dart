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

/// The seven days (Monday to Sunday) of the week that contains [day].
List<DateTime> weekDaysOf(DateTime day) {
  final start = dateOnly(day);
  final monday = DateTime(
    start.year,
    start.month,
    start.day - (start.weekday - 1),
  );
  return [
    for (var i = 0; i < 7; i++)
      DateTime(monday.year, monday.month, monday.day + i),
  ];
}

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A date written out, like "Wednesday, 10 December".
String formatLongDate(DateTime date) {
  return '${weekdayNames[date.weekday - 1]}, '
      '${date.day} ${monthNames[date.month - 1]}';
}

/// A month and year, like "December 2026".
String formatMonthYear(DateTime date) {
  return '${monthNames[date.month - 1]} ${date.year}';
}