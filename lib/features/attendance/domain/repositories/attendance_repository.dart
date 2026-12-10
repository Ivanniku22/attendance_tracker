import '../entities/attendance_record.dart';

abstract class AttendanceRepository {
  Stream<List<AttendanceRecord>> watchRecords();

  /// The record for one class on one day, or null if it hasn't been marked.
  Future<AttendanceRecord?> findRecord({
    required String slotId,
    required DateTime date,
  });

  /// Adds the record, or replaces it if one with the same id already exists.
  Future<void> saveRecord(AttendanceRecord record);

  Future<void> deleteRecord(String id);
}