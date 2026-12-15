import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../attendance/domain/usecases/watch_attendance.dart';
import '../../../subjects/domain/usecases/watch_subjects.dart';
import '../../../timetable/domain/usecases/watch_slots.dart';
import 'calendar_event.dart';
import 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  CalendarBloc({
    required WatchAttendance watchAttendance,
    required WatchSubjects watchSubjects,
    required WatchSlots watchSlots,
  })  : _watchAttendance = watchAttendance,
        _watchSubjects = watchSubjects,
        _watchSlots = watchSlots,
        super(const CalendarLoading()) {
    on<CalendarStarted>(_onStarted);
  }

  final WatchAttendance _watchAttendance;
  final WatchSubjects _watchSubjects;
  final WatchSlots _watchSlots;

  Future<void> _onStarted(
      CalendarStarted event,
      Emitter<CalendarState> emit,
      ) async {
    final combined = Rx.combineLatest3(
      _watchAttendance(),
      _watchSubjects(),
      _watchSlots(),
          (records, subjects, slots) => CalendarLoaded(
        records: records,
        subjects: subjects,
        slots: slots,
      ),
    );

    await emit.forEach<CalendarLoaded>(
      combined,
      onData: (loaded) => loaded,
      onError: (error, stackTrace) =>
      const CalendarFailure('Could not load your calendar'),
    );
  }
}