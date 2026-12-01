import 'package:equatable/equatable.dart';

sealed class SubjectsEvent extends Equatable {
  const SubjectsEvent();

  @override
  List<Object?> get props => [];
}

class SubjectsRequested extends SubjectsEvent {
  const SubjectsRequested();
}

class AttendanceMarked extends SubjectsEvent {
  const AttendanceMarked({required this.subjectId, required this.present});

  final String subjectId;
  final bool present;

  @override
  List<Object?> get props => [subjectId, present];
}