import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/attendance/data/datasources/attendance_records_table.dart';
import '../../features/attendance/domain/entities/attendance_record.dart';
import '../../features/subjects/data/datasources/subject_table.dart';
import '../../features/timetable/data/datasources/timetable_slots_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [SubjectsTable, TimetableSlotsTable, AttendanceRecordsTable],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(timetableSlotsTable);
      }
      if (from < 3) {
        await m.createTable(attendanceRecordsTable);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'attendance_tracker');
  }
}