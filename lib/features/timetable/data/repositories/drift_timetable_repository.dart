import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/timetable_slot.dart';
import '../../domain/repositories/timetable_repository.dart';
import '../mappers/timetable_slot_mapper.dart';


class DriftTimetableRepository implements TimetableRepository {
  DriftTimetableRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<TimetableSlot>> watchSlots() {
    return _db.select(_db.timetableSlotsTable).watch().map(
          (rows) => rows.map((row) => row.toEntity()).toList(),
    );
  }

  @override
  Future<void> addSlot(TimetableSlot slot) async {
    await _db.into(_db.timetableSlotsTable).insert(slot.toCompanion());
  }

  @override
  Future<void> updateSlot(TimetableSlot slot) async {
    await (_db.update(_db.timetableSlotsTable)
      ..where((t) => t.id.equals(slot.id)))
        .write(
      TimetableSlotsTableCompanion(
        subjectId: Value(slot.subjectId),
        weekday: Value(slot.weekday),
        startMinutes: Value(slot.startMinutes),
        endMinutes: Value(slot.endMinutes),
      ),
    );
  }

  @override
  Future<void> deleteSlot(String id) async {
    await (_db.delete(_db.timetableSlotsTable)
      ..where((t) => t.id.equals(id)))
        .go();
  }
}