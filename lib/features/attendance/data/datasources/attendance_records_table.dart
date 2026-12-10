import 'package:drift/drift.dart';


import '../../../subjects/data/datasources/subject_table.dart';
import '../../../timetable/data/datasources/timetable_slots_table.dart';
import '../../domain/entities/attendance_record.dart';

@DataClassName('AttendanceRecordRow')
class AttendanceRecordsTable extends Table {
  TextColumn get id => text()();

  TextColumn get subjectId =>
      text().references(SubjectsTable, #id, onDelete: KeyAction.cascade)();

  TextColumn get slotId => text()
      .nullable()
      .references(TimetableSlotsTable, #id, onDelete: KeyAction.setNull)();

  TextColumn get date => text()();

  TextColumn get status => textEnum<AttendanceStatus>()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {slotId, date},
  ];
}