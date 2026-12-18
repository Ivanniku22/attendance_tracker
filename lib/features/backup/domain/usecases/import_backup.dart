import '../../../../core/errors/validation_exception.dart';
import '../repositories/backup_repository.dart';

class ImportBackup {
  const ImportBackup(this._repository);

  final BackupRepository _repository;

  // A semester of attendance is a few hundred KB at most.
  // Anything this large is not one of our backups.
  static const _maxLength = 10 * 1000 * 1000;

  Future<void> call(String json) async {
    final text = json.trim();

    if (text.isEmpty) {
      throw const ValidationException('This file is empty');
    }
    if (text.length > _maxLength) {
      throw const ValidationException(
        "This file is too big to be a Bunkd backup",
      );
    }

    await _repository.importJson(text);
  }
}