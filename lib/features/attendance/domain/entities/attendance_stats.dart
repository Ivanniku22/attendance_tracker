import 'package:equatable/equatable.dart';

import 'attendance_record.dart';

/// How safe a subject's attendance is. The screens turn this into
/// colors (green, amber, red).
enum AttendanceHealth { noData, safe, warning, danger }

class AttendanceStats extends Equatable {
  const AttendanceStats({
    required this.attended,
    required this.held,
    required this.requiredPercent,
    this.cancelled = 0,
  });

  /// Counts one subject's records.
  /// Present = attended and held. Absent = held only.
  /// Cancelled = counted separately and ignored by the percentage.
  factory AttendanceStats.fromRecords(
      Iterable<AttendanceRecord> records, {
        required int requiredPercent,
      }) {
    var attended = 0;
    var held = 0;
    var cancelled = 0;

    for (final record in records) {
      switch (record.status) {
        case AttendanceStatus.present:
          attended++;
          held++;
        case AttendanceStatus.absent:
          held++;
        case AttendanceStatus.cancelled:
          cancelled++;
      }
    }

    return AttendanceStats(
      attended: attended,
      held: held,
      requiredPercent: requiredPercent,
      cancelled: cancelled,
    );
  }

  final int attended;

  /// Classes that actually happened (attended + missed). This is the "total".
  final int held;

  final int requiredPercent;

  /// Classes that were cancelled. They don't count for or against you.
  final int cancelled;

  /// Classes that happened and you weren't there.
  int get missed => held - attended;

  // Keeps the maths safe even if a strange target ever sneaks in.
  int get _target => requiredPercent.clamp(1, 99).toInt();

  bool get hasData => held > 0;

  double get percentage => held == 0 ? 0 : attended / held * 100;

  /// How many more classes can be missed while staying at or above the target.
  int get classesCanSkip {
    final value = (attended * 100) ~/ _target - held;
    return value < 0 ? 0 : value;
  }

  /// How many classes in a row must be attended to reach the target.
  int get classesToAttend {
    final numerator = _target * held - 100 * attended;
    if (numerator <= 0) return 0;
    final denominator = 100 - _target;
    return (numerator + denominator - 1) ~/ denominator; // round up
  }

  AttendanceHealth get health {
    if (!hasData) return AttendanceHealth.noData;
    if (attended * 100 < _target * held) return AttendanceHealth.danger;
    if (classesCanSkip <= 1) return AttendanceHealth.warning;
    return AttendanceHealth.safe;
  }

  @override
  List<Object?> get props => [attended, held, requiredPercent, cancelled];
}