import 'package:uuid/uuid.dart';

import '../entities/subject.dart';
import '../repositories/subject_repository.dart';
import '../validators/subject_validator.dart';

class AddSubject {
  const AddSubject(this._repository);

  final SubjectRepository _repository;

  Future<void> call({
    required String name,
    int requiredPercent = 75,
  }) async {
    final cleanName = SubjectValidator.validate(
      name: name,
      requiredPercent: requiredPercent,
    );

    await _repository.addSubject(
      Subject(
        id: const Uuid().v4(),
        name: cleanName,
        requiredPercent: requiredPercent,
      ),
    );
  }
}