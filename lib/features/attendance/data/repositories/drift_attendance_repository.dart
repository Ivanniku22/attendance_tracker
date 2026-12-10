import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/day_utils.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../mappers/attendance_record_mapper.dart';

class DriftAttendanceRepository implements AttendanceRepository {
  DriftAttendanceRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<AttendanceRecord>> watchRecords() {
    return _db.select(_db.attendanceRecordsTable).watch().map(
          (rows) => rows.map((row) => row.toEntity()).toList(),
    );
  }

  @override
  Future<AttendanceRecord?> findRecord({
    required String slotId,
    required DateTime date,
  }) async {
    final row = await (_db.select(_db.attendanceRecordsTable)
      ..where(
            (t) => t.slotId.equals(slotId) & t.date.equals(toDateKey(date)),
      ))
        .getSingleOrNull();

    return row?.toEntity();
  }

  @override
  Future<void> saveRecord(AttendanceRecord record) async {
    await _db
        .into(_db.attendanceRecordsTable)
        .insertOnConflictUpdate(record.toCompanion());
  }

  @override
  Future<void> deleteRecord(String id) async {
    await (_db.delete(_db.attendanceRecordsTable)
      ..where((t) => t.id.equals(id)))
        .go();
  }
}