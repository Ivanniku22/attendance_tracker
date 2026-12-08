import 'package:drift/drift.dart';

import '../../../subjects/data/datasources/subject_table.dart';


@DataClassName('TimetableSlotRow')
class TimetableSlotsTable extends Table {
  TextColumn get id => text()();

  TextColumn get subjectId =>
      text().references(SubjectsTable, #id, onDelete: KeyAction.cascade)();

  IntColumn get weekday => integer()();
  IntColumn get startMinutes => integer()();
  IntColumn get endMinutes => integer()();

  @override
  Set<Column> get primaryKey => {id};
}