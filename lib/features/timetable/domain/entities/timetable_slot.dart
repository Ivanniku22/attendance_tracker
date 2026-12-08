import 'package:equatable/equatable.dart';

class TimetableSlot extends Equatable {
  const TimetableSlot({
    required this.id,
    required this.subjectId,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
  });

  final String id;
  final String subjectId;

  /// 1 = Monday ... 7 = Sunday (same as DateTime.weekday)
  final int weekday;

  /// Minutes since midnight. 9:00 AM = 540.
  final int startMinutes;
  final int endMinutes;

  TimetableSlot copyWith({
    String? subjectId,
    int? weekday,
    int? startMinutes,
    int? endMinutes,
  }) {
    return TimetableSlot(
      id: id,
      subjectId: subjectId ?? this.subjectId,
      weekday: weekday ?? this.weekday,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
    );
  }

  @override
  List<Object?> get props =>
      [id, subjectId, weekday, startMinutes, endMinutes];
}