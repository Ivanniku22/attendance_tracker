import 'package:equatable/equatable.dart';

import '../../../attendance/domain/entities/attendance_record.dart';

sealed class TodayEvent extends Equatable {
  const TodayEvent();

  @override
  List<Object?> get props => [];
}

class TodayStarted extends TodayEvent {
  const TodayStarted();
}

class ClassMarked extends TodayEvent {
  const ClassMarked({
    required this.subjectId,
    required this.slotId,
    required this.date,
    required this.status,
  });

  final String subjectId;
  final String slotId;
  final DateTime date;
  final AttendanceStatus status;

  @override
  List<Object?> get props => [subjectId, slotId, date, status];
}

class MarkCleared extends TodayEvent {
  const MarkCleared(this.record);

  final AttendanceRecord record;

  @override
  List<Object?> get props => [record];
}