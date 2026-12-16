import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/errors/validation_exception.dart';
import '../../../../core/utils/user_message.dart';
import '../../../attendance/domain/usecases/clear_attendance.dart';
import '../../../attendance/domain/usecases/mark_attendance.dart';
import '../../../attendance/domain/usecases/watch_attendance.dart';
import '../../../subjects/domain/usecases/watch_subjects.dart';
import '../../../timetable/domain/usecases/watch_slots.dart';
import 'today_event.dart';
import 'today_state.dart';

class TodayBloc extends Bloc<TodayEvent, TodayState> {
  TodayBloc({
    required WatchSlots watchSlots,
    required WatchSubjects watchSubjects,
    required WatchAttendance watchAttendance,
    required MarkAttendance markAttendance,
    required ClearAttendance clearAttendance,
  })  : _watchSlots = watchSlots,
        _watchSubjects = watchSubjects,
        _watchAttendance = watchAttendance,
        _markAttendance = markAttendance,
        _clearAttendance = clearAttendance,
        super(const TodayLoading()) {
    on<TodayStarted>(_onStarted);
    on<ClassMarked>(_onMarked);
    on<MarkCleared>(_onCleared);
  }

  final WatchSlots _watchSlots;
  final WatchSubjects _watchSubjects;
  final WatchAttendance _watchAttendance;
  final MarkAttendance _markAttendance;
  final ClearAttendance _clearAttendance;

  Future<void> _onStarted(
      TodayStarted event,
      Emitter<TodayState> emit,
      ) async {
    final combined = Rx.combineLatest3(
      _watchSlots(),
      _watchSubjects(),
      _watchAttendance(),
          (slots, subjects, records) => TodayLoaded(
        slots: slots,
        subjects: subjects,
        records: records,
      ),
    );

    await emit.forEach<TodayLoaded>(
      combined,
      onData: (loaded) => loaded,
      onError: (error, stackTrace) =>
      const TodayFailure('Could not load your classes'),
    );
  }

  Future<void> _onMarked(ClassMarked event, Emitter<TodayState> emit) {
    return _run(
      emit,
          () => _markAttendance(
        subjectId: event.subjectId,
        slotId: event.slotId,
        date: event.date,
        status: event.status,
      ),
    );
  }

  Future<void> _onCleared(MarkCleared event, Emitter<TodayState> emit) {
    return _run(emit, () => _clearAttendance(event.record));
  }

  /// Runs a change and turns any failure into a message for the screen.
  Future<void> _run(
      Emitter<TodayState> emit,
      Future<void> Function() action,
      ) async {
    try {
      await action();
    } on ValidationException catch (e) {
      _emitError(emit, e.message);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      _emitError(emit, 'Something went wrong. Please try again.');
    }
  }

  void _emitError(Emitter<TodayState> emit, String message) {
    final current = state;
    if (current is TodayLoaded) {
      emit(
        TodayLoaded(
          slots: current.slots,
          subjects: current.subjects,
          records: current.records,
          feedback: UserMessage(message),
        ),
      );
    }
  }
}