import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subject_repository.dart';
import '../mappers/subject_mapper.dart';

class DriftSubjectRepository implements SubjectRepository {
  DriftSubjectRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Subject>> watchSubjects() {
    final query = _db.select(_db.subjectsTable)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);

    return query.watch().map(
          (rows) => rows.map((row) => row.toEntity()).toList(),
    );
  }

  @override
  Future<void> addSubject(Subject subject) async {
    await _db.into(_db.subjectsTable).insert(subject.toCompanion());
  }

  @override
  Future<void> updateSubject(Subject subject) async {
    await (_db.update(_db.subjectsTable)
      ..where((t) => t.id.equals(subject.id)))
        .write(
      SubjectsTableCompanion(
        name: Value(subject.name),
        requiredPercent: Value(subject.requiredPercent),
      ),
    );
  }

  @override
  Future<void> deleteSubject(String id) async {
    await (_db.delete(_db.subjectsTable)..where((t) => t.id.equals(id))).go();
  }
}