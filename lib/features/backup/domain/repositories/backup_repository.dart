abstract class BackupRepository {
  /// Everything the user has saved (subjects, timetable classes and marks),
  /// written as JSON text.
  Future<String> exportJson();

  /// Replaces everything on the phone with the contents of a backup.
  /// Throws a [ValidationException] if the text isn't a valid backup.
  Future<void> importJson(String json);
}