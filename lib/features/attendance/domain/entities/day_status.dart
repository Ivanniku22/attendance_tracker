import 'attendance_record.dart';

/// How a whole day went, summed up from that day's records.
enum DayStatus { none, allPresent, allAbsent, mixed, onlyCancelled }

/// Works out the status of one day from that day's records.
/// Cancelled classes are ignored, unless they're all there is.
DayStatus dayStatusOf(Iterable<AttendanceRecord> records) {
  var present = 0;
  var absent = 0;
  var cancelled = 0;

  for (final record in records) {
    switch (record.status) {
      case AttendanceStatus.present:
        present++;
      case AttendanceStatus.absent:
        absent++;
      case AttendanceStatus.cancelled:
        cancelled++;
    }
  }

  if (present > 0 && absent > 0) return DayStatus.mixed;
  if (present > 0) return DayStatus.allPresent;
  if (absent > 0) return DayStatus.allAbsent;
  if (cancelled > 0) return DayStatus.onlyCancelled;
  return DayStatus.none;
}