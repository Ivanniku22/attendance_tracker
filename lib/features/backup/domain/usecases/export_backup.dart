import '../repositories/backup_repository.dart';

class ExportBackup {
  const ExportBackup(this._repository);

  final BackupRepository _repository;

  /// Everything the user has saved, written as JSON text.
  Future<String> call() => _repository.exportJson();
}