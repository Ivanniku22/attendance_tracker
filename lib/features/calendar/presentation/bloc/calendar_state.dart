import 'package:equatable/equatable.dart';

import '../../../../core/utils/day_utils.dart';
import '../../../attendance/domain/entities/attendance_record.dart';
import '../../../attendance/domain/entities/day_status.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../../timetable/domain/entities/timetable_slot.dart';

/// One line in a day's details: a mark, its subject, and its class (if any).
class CalendarEntry extends Equatable {
  const CalendarEntry({
    required this.record,
    required this.subject,
    this.slot,
  });

  final AttendanceRecord record;
  final Subject subject;

  /// Empty if the class was later deleted from the timetable,
  /// or if it was an extra class.
  final TimetableSlot? slot;

  @override
  List<Object?> get props => [record, subject, slot];
}

sealed class CalendarState extends Equatable {
  const CalendarState();

  @override
  List<Object?> get props => [];
}

class CalendarLoading extends CalendarState {
  const CalendarLoading();
}

class CalendarLoaded extends CalendarState {
  CalendarLoaded({
    required this.records,
    required this.subjects,
    required this.slots,
  });

  final List<AttendanceRecord> records;
  final List<Subject> subjects;
  final List<TimetableSlot> slots;

  // Filed away once, so looking up a day is quick.
  late final Map<String, List<AttendanceRecord>> _byDay = _groupByDay();
  late final Map<String, Subject> _subjectsById = {
    for (final subject in subjects) subject.id: subject,
  };
  late final Map<String, TimetableSlot> _slotsById = {
    for (final slot in slots) slot.id: slot,
  };

  Map<String, List<AttendanceRecord>> _groupByDay() {
    final map = <String, List<AttendanceRecord>>{};
    for (final record in records) {
      map.putIfAbsent(toDateKey(record.date), () => []).add(record);
    }
    return map;
  }

  /// All the marks on one day.
  List<AttendanceRecord> recordsOn(DateTime day) =>
      _byDay[toDateKey(day)] ?? const [];

  /// How the day went, for the dot on the grid.
  DayStatus statusOn(DateTime day) => dayStatusOf(recordsOn(day));

  /// The marks on one day with their subject and class, in time order.
  List<CalendarEntry> entriesOn(DateTime day) {
    final entries = <CalendarEntry>[];

    for (final record in recordsOn(day)) {
      final subject = _subjectsById[record.subjectId];
      if (subject == null) continue;

      final slotId = record.slotId;
      entries.add(
        CalendarEntry(
          record: record,
          subject: subject,
          slot: slotId == null ? null : _slotsById[slotId],
        ),
      );
    }

    entries.sort((a, b) {
      final aStart = a.slot?.startMinutes ?? 24 * 60;
      final bStart = b.slot?.startMinutes ?? 24 * 60;
      final byTime = aStart.compareTo(bStart);
      if (byTime != 0) return byTime;
      return a.subject.name.compareTo(b.subject.name);
    });

    return entries;
  }

  @override
  List<Object?> get props => [records, subjects, slots];
}

class CalendarFailure extends CalendarState {
  const CalendarFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}