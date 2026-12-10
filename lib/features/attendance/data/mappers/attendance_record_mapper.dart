import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/day_utils.dart';
import '../../domain/entities/attendance_record.dart';

extension AttendanceRecordRowMapper on AttendanceRecordRow {
  AttendanceRecord toEntity() {
    return AttendanceRecord(
      id: id,
      subjectId: subjectId,
      slotId: slotId,
      date: fromDateKey(date),
      status: status,
    );
  }
}

extension AttendanceRecordMapper on AttendanceRecord {
  AttendanceRecordsTableCompanion toCompanion() {
    return AttendanceRecordsTableCompanion.insert(
      id: id,
      subjectId: subjectId,
      slotId: Value(slotId),
      date: toDateKey(date),
      status: status,
    );
  }
}