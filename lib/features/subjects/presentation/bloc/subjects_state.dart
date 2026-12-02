import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

class SubjectsFeedback extends Equatable {
  SubjectsFeedback.error(this.message)
      : isError = true,
        id = DateTime.now().microsecondsSinceEpoch;

  SubjectsFeedback.success(this.message)
      : isError = false,
        id = DateTime.now().microsecondsSinceEpoch;

  final String message;
  final bool isError;
  final int id;

  @override
  List<Object?> get props => [message, isError, id];
}

sealed class SubjectsState extends Equatable {
  const SubjectsState();

  @override
  List<Object?> get props => [];
}

class SubjectsLoading extends SubjectsState {
  const SubjectsLoading();
}

class SubjectsLoaded extends SubjectsState {
  const SubjectsLoaded(this.subjects, {this.feedback});

  final List<Subject> subjects;
  final SubjectsFeedback? feedback;

  @override
  List<Object?> get props => [subjects, feedback];
}

class SubjectsFailure extends SubjectsState {
  const SubjectsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}