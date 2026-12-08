import 'package:equatable/equatable.dart';

import '../../domain/entities/timetable_slot.dart';

sealed class TimetableEvent extends Equatable {
  const TimetableEvent();

  @override
  List<Object?> get props => [];
}

class TimetableStarted extends TimetableEvent {
  const TimetableStarted();
}

class SlotAdded extends TimetableEvent {
  const SlotAdded({
    required this.subjectId,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
  });

  final String subjectId;
  final int weekday;
  final int startMinutes;
  final int endMinutes;

  @override
  List<Object?> get props => [subjectId, weekday, startMinutes, endMinutes];
}

class SlotUpdated extends TimetableEvent {
  const SlotUpdated(this.slot);

  final TimetableSlot slot;

  @override
  List<Object?> get props => [slot];
}

class SlotDeleted extends TimetableEvent {
  const SlotDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}