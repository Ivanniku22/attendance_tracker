import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

sealed class SubjectsEvent extends Equatable {
  const SubjectsEvent();

  @override
  List<Object?> get props => [];
}

class SubjectsStarted extends SubjectsEvent {
  const SubjectsStarted();
}

class SubjectAdded extends SubjectsEvent {
  const SubjectAdded({required this.name, this.requiredPercent = 75});

  final String name;
  final int requiredPercent;

  @override
  List<Object?> get props => [name, requiredPercent];
}

class SubjectUpdated extends SubjectsEvent {
  const SubjectUpdated(this.subject);

  final Subject subject;

  @override
  List<Object?> get props => [subject];
}

class SubjectDeleted extends SubjectsEvent {
  const SubjectDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}