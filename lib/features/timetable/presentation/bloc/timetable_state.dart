import 'package:equatable/equatable.dart';

import '../../../../core/utils/user_message.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../domain/entities/timetable_slot.dart';

sealed class TimetableState extends Equatable {
  const TimetableState();

  @override
  List<Object?> get props => [];
}

class TimetableLoading extends TimetableState {
  const TimetableLoading();
}

class TimetableLoaded extends TimetableState {
  const TimetableLoaded({
    required this.slots,
    required this.subjects,
    this.feedback,
  });

  final List<TimetableSlot> slots;
  final List<Subject> subjects;
  final UserMessage? feedback;

  /// The classes on one day (1 = Monday ... 7 = Sunday), already in time order.
  List<TimetableSlot> slotsOn(int weekday) =>
      slots.where((slot) => slot.weekday == weekday).toList();

  /// Turns a subject's id tag into its name.
  String subjectNameOf(String subjectId) {
    for (final subject in subjects) {
      if (subject.id == subjectId) return subject.name;
    }
    return 'Unknown subject';
  }

  @override
  List<Object?> get props => [slots, subjects, feedback];
}

class TimetableFailure extends TimetableState {
  const TimetableFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}