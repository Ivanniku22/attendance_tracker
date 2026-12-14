import '../../../../core/utils/day_utils.dart';

/// Which days can be marked or changed: the current week, Monday to Sunday.
class EditWindow {
  EditWindow._();

  /// The Monday of the week that contains [today].
  static DateTime startOfWeek(DateTime today) {
    final day = dateOnly(today);
    return DateTime(day.year, day.month, day.day - (day.weekday - 1));
  }

  /// The Sunday of that same week.
  static DateTime endOfWeek(DateTime today) {
    final start = startOfWeek(today);
    return DateTime(start.year, start.month, start.day + 6);
  }

  /// True if [date] falls inside the current week.
  static bool canEdit(DateTime date, {required DateTime today}) {
    final day = dateOnly(date);
    return !day.isBefore(startOfWeek(today)) && !day.isAfter(endOfWeek(today));
  }
}