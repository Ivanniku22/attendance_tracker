import 'package:equatable/equatable.dart';

enum AttendanceStatus { present, absent, cancelled }

class AttendanceRecord extends Equatable {
  const AttendanceRecord({
    required this.id,
    required this.subjectId,
    required this.date,
    required this.status,
    this.slotId,
  });

  final String id;
  final String subjectId;

  final String? slotId;

  /// The calendar day. The time of day is ignored (we keep it at midnight).
  final DateTime date;

  final AttendanceStatus status;

  AttendanceRecord copyWith({AttendanceStatus? status}) {
    return AttendanceRecord(
      id: id,
      subjectId: subjectId,
      slotId: slotId,
      date: date,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, subjectId, slotId, date, status];
}