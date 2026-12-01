import 'package:flutter_bloc/flutter_bloc.dart';
import 'subject.dart';
import 'subjects_state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit() : super(const SubjectsLoading());

  Future<void> loadSubjects() async {
    emit(const SubjectsLoading());
    try {
      await Future.delayed(const Duration(seconds: 2)); // pretend this is a network call
      emit(const SubjectsLoaded([
        Subject(id: '1', name: 'Mathematics', attended: 18, total: 20),
        Subject(id: '2', name: 'Physics', attended: 12, total: 20),
        Subject(id: '3', name: 'Chemistry', attended: 15, total: 18),
      ]));
    } catch (e) {
      emit(const SubjectsFailure('Could not load subjects'));
    }
  }
}