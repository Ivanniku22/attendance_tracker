import 'package:drift/drift.dart';

@DataClassName('SubjectRow')
class SubjectsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get requiredPercent => integer()();

  @override
  Set<Column> get primaryKey => {id};
}