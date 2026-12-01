import 'package:flutter_bloc/flutter_bloc.dart';
import 'subject.dart';
import 'subjects_event.dart';
import 'subjects_state.dart';

class SubjectsBloc extends Bloc<SubjectsEvent, SubjectsState> {
  SubjectsBloc() : super(const SubjectsLoading()) {
    on<SubjectsRequested>(_onRequested);
    on<AttendanceMarked>(_onAttendanceMarked);
  }

  Future<void> _onRequested(
      SubjectsRequested event,
      Emitter<SubjectsState> emit,
      ) async {
    emit(const SubjectsLoading());
    try {
      await Future.delayed(const Duration(seconds: 2));
      emit(const SubjectsLoaded([
        Subject(id: '1', name: 'Mathematics', attended: 18, total: 20),
        Subject(id: '2', name: 'Physics', attended: 12, total: 20),
        Subject(id: '3', name: 'Chemistry', attended: 15, total: 18),
      ]));
    } catch (e) {
      emit(const SubjectsFailure('Could not load subjects'));
    }
  }

  void _onAttendanceMarked(
      AttendanceMarked event,
      Emitter<SubjectsState> emit,
      ) {
    final current = state;
    if (current is! SubjectsLoaded) return;

    final updated = current.subjects.map((s) {
      if (s.id != event.subjectId) return s;
      return s.copyWith(
        attended: event.present ? s.attended + 1 : s.attended,
        total: s.total + 1,
      );
    }).toList();

    emit(SubjectsLoaded(updated));
  }
}