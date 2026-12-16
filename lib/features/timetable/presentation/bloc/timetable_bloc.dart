import 'package:attendance_tracker/core/errors/validation_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/utils/user_message.dart';
import '../../../subjects/domain/usecases/watch_subjects.dart';
import '../../domain/usecases/add_slot.dart';
import '../../domain/usecases/delete_slot.dart';
import '../../domain/usecases/update_slot.dart';
import '../../domain/usecases/watch_slots.dart';
import 'timetable_event.dart';
import 'timetable_state.dart';

class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  TimetableBloc({
    required WatchSlots watchSlots,
    required WatchSubjects watchSubjects,
    required AddSlot addSlot,
    required UpdateSlot updateSlot,
    required DeleteSlot deleteSlot,
  })  : _watchSlots = watchSlots,
        _watchSubjects = watchSubjects,
        _addSlot = addSlot,
        _updateSlot = updateSlot,
        _deleteSlot = deleteSlot,
        super(const TimetableLoading()) {
    on<TimetableStarted>(_onStarted);
    on<SlotAdded>(_onAdded);
    on<SlotUpdated>(_onUpdated);
    on<SlotDeleted>(_onDeleted);
  }

  final WatchSlots _watchSlots;
  final WatchSubjects _watchSubjects;
  final AddSlot _addSlot;
  final UpdateSlot _updateSlot;
  final DeleteSlot _deleteSlot;

  Future<void> _onStarted(
      TimetableStarted event,
      Emitter<TimetableState> emit,
      ) async {
    final combined = Rx.combineLatest2(
      _watchSlots(),
      _watchSubjects(),
          (slots, subjects) => TimetableLoaded(slots: slots, subjects: subjects),
    );

    await emit.forEach<TimetableLoaded>(
      combined,
      onData: (loaded) => loaded,
      onError: (error, stackTrace) =>
      const TimetableFailure('Could not load the timetable'),
    );
  }

  Future<void> _onAdded(SlotAdded event, Emitter<TimetableState> emit) {
    return _run(
      emit,
          () => _addSlot(
        subjectId: event.subjectId,
        weekday: event.weekday,
        startMinutes: event.startMinutes,
        endMinutes: event.endMinutes,
      ),
    );
  }

  Future<void> _onUpdated(SlotUpdated event, Emitter<TimetableState> emit) {
    return _run(emit, () => _updateSlot(event.slot));
  }

  Future<void> _onDeleted(SlotDeleted event, Emitter<TimetableState> emit) {
    return _run(emit, () => _deleteSlot(event.id));
  }

  /// Runs a change and turns any failure into a message for the screen.
  Future<void> _run(
      Emitter<TimetableState> emit,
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

  void _emitError(Emitter<TimetableState> emit, String message) {
    final current = state;
    if (current is TimetableLoaded) {
      emit(
        TimetableLoaded(
          slots: current.slots,
          subjects: current.subjects,
          feedback: UserMessage(message),
        ),
      );
    }
  }
}