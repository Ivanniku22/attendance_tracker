import 'package:equatable/equatable.dart';

import '../../../../core/utils/user_message.dart';
import '../../domain/entities/subject.dart';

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
  final UserMessage? feedback;

  @override
  List<Object?> get props => [subjects, feedback];
}

class SubjectsFailure extends SubjectsState {
  const SubjectsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}