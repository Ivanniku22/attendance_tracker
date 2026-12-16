import 'package:attendance_tracker/core/errors/validation_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/user_message.dart';
import '../../domain/entities/subject.dart';
import '../../domain/usecases/add_subject.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/update_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'subjects_event.dart';
import 'subjects_state.dart';

class SubjectsBloc extends Bloc<SubjectsEvent, SubjectsState> {
  SubjectsBloc({
    required WatchSubjects watchSubjects,
    required AddSubject addSubject,
    required UpdateSubject updateSubject,
    required DeleteSubject deleteSubject,
  })  : _watchSubjects = watchSubjects,
        _addSubject = addSubject,
        _updateSubject = updateSubject,
        _deleteSubject = deleteSubject,
        super(const SubjectsLoading()) {
    on<SubjectsStarted>(_onStarted);
    on<SubjectAdded>(_onAdded);
    on<SubjectUpdated>(_onUpdated);
    on<SubjectDeleted>(_onDeleted);
  }

  final WatchSubjects _watchSubjects;
  final AddSubject _addSubject;
  final UpdateSubject _updateSubject;
  final DeleteSubject _deleteSubject;

  Future<void> _onStarted(
      SubjectsStarted event,
      Emitter<SubjectsState> emit,
      ) async {
    await emit.forEach<List<Subject>>(
      _watchSubjects(),
      onData: (subjects) => SubjectsLoaded(subjects),
      onError: (error, stackTrace) =>
      const SubjectsFailure('Could not load subjects'),
    );
  }

  Future<void> _onAdded(SubjectAdded event, Emitter<SubjectsState> emit) {
    return _run(
      emit,
          () => _addSubject(
        name: event.name,
        requiredPercent: event.requiredPercent,
      ),
    );
  }

  Future<void> _onUpdated(SubjectUpdated event, Emitter<SubjectsState> emit) {
    return _run(emit, () => _updateSubject(event.subject));
  }

  Future<void> _onDeleted(SubjectDeleted event, Emitter<SubjectsState> emit) {
    return _run(emit, () => _deleteSubject(event.id));
  }


  Future<void> _run(
      Emitter<SubjectsState> emit,
      Future<void> Function() action,
      ) async {
    try {
      await action();
    } on ValidationException catch (e) {
      _emitError(emit, e.message);
    } catch (error, stackTrace) {
      addError(error, stackTrace); // lets a logger see the real cause later
      _emitError(emit, 'Something went wrong. Please try again.');
    }
  }

  void _emitError(Emitter<SubjectsState> emit, String message) {
    final current = state;
    if (current is SubjectsLoaded) {
      emit(
        SubjectsLoaded(
          current.subjects,
          feedback: UserMessage(message),
        ),
      );
    }
  }
}