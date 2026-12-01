import 'package:equatable/equatable.dart';
import 'subject.dart';

sealed class SubjectsState extends Equatable {
  const SubjectsState();

  @override
  List<Object?> get props => [];
}

class SubjectsLoading extends SubjectsState {
  const SubjectsLoading();
}

class SubjectsLoaded extends SubjectsState {
  const SubjectsLoaded(this.subjects);

  final List<Subject> subjects;

  @override
  List<Object?> get props => [subjects];
}

class SubjectsFailure extends SubjectsState {
  const SubjectsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}