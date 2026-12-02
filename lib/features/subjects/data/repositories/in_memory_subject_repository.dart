import 'dart:async';

import '../../domain/entities/subject.dart';
import '../../domain/repositories/subject_repository.dart';

class InMemorySubjectRepository implements SubjectRepository {
  InMemorySubjectRepository([List<Subject> initial = const []])
      : _subjects = List.of(initial);

  final List<Subject> _subjects;
  final _controller = StreamController<List<Subject>>.broadcast();

  void _notify() => _controller.add(List.unmodifiable(_subjects));

  @override
  Stream<List<Subject>> watchSubjects() async* {
    yield List.unmodifiable(_subjects);
    yield* _controller.stream;
  }

  @override
  Future<void> addSubject(Subject subject) async {
    _subjects.add(subject);
    _notify();
  }

  @override
  Future<void> updateSubject(Subject subject) async {
    final index = _subjects.indexWhere((s) => s.id == subject.id);
    if (index == -1) return;
    _subjects[index] = subject;
    _notify();
  }

  @override
  Future<void> deleteSubject(String id) async {
    _subjects.removeWhere((s) => s.id == id);
    _notify();
  }
}