import '../entities/subject.dart';
import '../repositories/subject_repository.dart';
import '../validators/subject_validator.dart';

class UpdateSubject {
  const UpdateSubject(this._repository);

  final SubjectRepository _repository;

  Future<void> call(Subject subject) async {
    final cleanName = SubjectValidator.validate(
      name: subject.name,
      requiredPercent: subject.requiredPercent,
    );

    await _repository.updateSubject(subject.copyWith(name: cleanName));
  }
}