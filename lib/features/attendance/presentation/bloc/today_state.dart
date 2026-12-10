import 'package:equatable/equatable.dart';

import '../../../../core/utils/day_utils.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../../timetable/domain/entities/timetable_slot.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/attendance_stats.dart';

/// One line on the Today page: a class, its subject, and your mark (if any).
class TodayClass extends Equatable {
  const TodayClass({
    required this.slot,
    required this.subject,
    this.record,
  });

  final TimetableSlot slot;
  final Subject subject;
  final AttendanceRecord? record;

  @override
  List<Object?> get props => [slot, subject, record];
}

class TodayFeedback extends Equatable {
  TodayFeedback(this.message) : id = DateTime.now().microsecondsSinceEpoch;

  final String message;
  final int id;

  @override
  List<Object?> get props => [message, id];
}

sealed class TodayState extends Equatable {
  const TodayState();

  @override
  List<Object?> get props => [];
}

class TodayLoading extends TodayState {
  const TodayLoading();
}

class TodayLoaded extends TodayState {
  const TodayLoaded({
    required this.slots,
    required this.subjects,
    required this.records,
    this.feedback,
  });

  final List<TimetableSlot> slots;
  final List<Subject> subjects;
  final List<AttendanceRecord> records;
  final TodayFeedback? feedback;

  /// The classes on a given day, in time order, each with its mark (if any).
  List<TodayClass> classesOn(DateTime date) {
    final day = dateOnly(date);
    final result = <TodayClass>[];

    for (final slot in slots) {
      if (slot.weekday != day.weekday) continue;

      final subject = _subjectById(slot.subjectId);
      if (subject == null) continue;

      result.add(
        TodayClass(
          slot: slot,
          subject: subject,
          record: _recordFor(slot.id, day),
        ),
      );
    }
    return result;
  }

  /// The counts and percentages for one subject.
  AttendanceStats statsFor(Subject subject) {
    return AttendanceStats.fromRecords(
      records.where((record) => record.subjectId == subject.id),
      requiredPercent: subject.requiredPercent,
    );
  }

  /// All subjects together. Only its percentage is meaningful, because
  /// every subject has its own target.
  AttendanceStats get overallStats {
    return AttendanceStats.fromRecords(records, requiredPercent: 75);
  }

  Subject? _subjectById(String id) {
    for (final subject in subjects) {
      if (subject.id == id) return subject;
    }
    return null;
  }

  AttendanceRecord? _recordFor(String slotId, DateTime day) {
    for (final record in records) {
      if (record.slotId == slotId && dateOnly(record.date) == day) {
        return record;
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [slots, subjects, records, feedback];
}

class TodayFailure extends TodayState {
  const TodayFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}