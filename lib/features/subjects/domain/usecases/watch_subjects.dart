import '../entities/subject.dart';
import '../repositories/subject_repository.dart';

class WatchSubjects {
  const WatchSubjects(this._repository);

  final SubjectRepository _repository;

  Stream<List<Subject>> call() => _repository.watchSubjects();
}