import 'dart:convert';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/validation_exception.dart';
import '../../../../core/utils/day_utils.dart';
import '../../../attendance/data/mappers/attendance_record_mapper.dart';
import '../../../attendance/domain/entities/attendance_record.dart';
import '../../../subjects/data/mappers/subject_mapper.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../../subjects/domain/validators/subject_validator.dart';
import '../../../timetable/data/mappers/timetable_slot_mapper.dart';
import '../../../timetable/domain/entities/timetable_slot.dart';
import '../../../timetable/domain/validators/slot_validator.dart';
import '../../domain/repositories/backup_repository.dart';

class DriftBackupRepository implements BackupRepository {
  DriftBackupRepository(this._db);

  final AppDatabase _db;

  static const _formatVersion = 1;

  static const _invalid = ValidationException("This isn't a valid Bunkd backup");

  // ---------------------------------------------------------------- export

  @override
  Future<String> exportJson() async {
    final subjects = <Subject>[];
    final slots = <TimetableSlot>[];
    final records = <AttendanceRecord>[];

    // One transaction, so all three lists come from the same moment.
    await _db.transaction(() async {
      final subjectRows = await _db.select(_db.subjectsTable).get();
      final slotRows = await _db.select(_db.timetableSlotsTable).get();
      final recordRows = await _db.select(_db.attendanceRecordsTable).get();

      subjects.addAll(subjectRows.map((row) => row.toEntity()));
      slots.addAll(slotRows.map((row) => row.toEntity()));
      records.addAll(recordRows.map((row) => row.toEntity()));
    });

    subjects.sort((a, b) => a.name.compareTo(b.name));
    slots.sort((a, b) {
      final byDay = a.weekday.compareTo(b.weekday);
      return byDay != 0 ? byDay : a.startMinutes.compareTo(b.startMinutes);
    });
    records.sort((a, b) => a.date.compareTo(b.date));

    final data = <String, Object?>{
      'app': 'Bunkd',
      'version': _formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'subjects': [
        for (final s in subjects)
          {'id': s.id, 'name': s.name, 'requiredPercent': s.requiredPercent},
      ],
      'slots': [
        for (final s in slots)
          {
            'id': s.id,
            'subjectId': s.subjectId,
            'weekday': s.weekday,
            'startMinutes': s.startMinutes,
            'endMinutes': s.endMinutes,
          },
      ],
      'records': [
        for (final r in records)
          {
            'id': r.id,
            'subjectId': r.subjectId,
            'slotId': r.slotId,
            'date': toDateKey(r.date),
            'status': r.status.name,
          },
      ],
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  // ---------------------------------------------------------------- import

  @override
  Future<void> importJson(String json) async {
    // 1. Check everything first. Nothing is changed if this throws.
    final backup = _parse(json);

    // 2. Replace everything in one all-or-nothing step. If anything fails
    //    halfway, the database goes back to exactly how it was.
    await _db.transaction(() async {
      await _db.delete(_db.attendanceRecordsTable).go();
      await _db.delete(_db.timetableSlotsTable).go();
      await _db.delete(_db.subjectsTable).go();

      // Subjects first, then classes, then marks, because each points at
      // the one before it.
      await _db.batch((batch) {
        batch.insertAll(
          _db.subjectsTable,
          [for (final s in backup.subjects) s.toCompanion()],
        );
        batch.insertAll(
          _db.timetableSlotsTable,
          [for (final s in backup.slots) s.toCompanion()],
        );
        batch.insertAll(
          _db.attendanceRecordsTable,
          [for (final r in backup.records) r.toCompanion()],
        );
      });
    });
  }

  _Backup _parse(String json) {
    final decoded = _decode(json);
    if (decoded is! Map<String, dynamic>) throw _invalid;

    final version = decoded['version'];
    if (version is! int || version < 1) throw _invalid;
    if (version > _formatVersion) {
      throw const ValidationException(
        'This backup was made by a newer version of the app. '
            'Please update the app first.',
      );
    }

    try {
      final subjects = [
        for (final item in _list(decoded, 'subjects')) _subject(item),
      ];
      final slots = [
        for (final item in _list(decoded, 'slots')) _slot(item),
      ];
      final records = [
        for (final item in _list(decoded, 'records')) _record(item),
      ];

      _checkConsistency(subjects, slots, records);
      return _Backup(subjects, slots, records);
    } catch (_) {
      // Anything wrong inside the file: one friendly message.
      throw _invalid;
    }
  }

  /// Every id is unique, and everything points at something that exists.
  void _checkConsistency(
      List<Subject> subjects,
      List<TimetableSlot> slots,
      List<AttendanceRecord> records,
      ) {
    final subjectIds = <String>{};
    for (final s in subjects) {
      if (!subjectIds.add(s.id)) throw _invalid;
    }

    final slotIds = <String>{};
    for (final s in slots) {
      if (!slotIds.add(s.id)) throw _invalid;
      if (!subjectIds.contains(s.subjectId)) throw _invalid;
    }

    final recordIds = <String>{};
    final classDays = <String>{};
    for (final r in records) {
      if (!recordIds.add(r.id)) throw _invalid;
      if (!subjectIds.contains(r.subjectId)) throw _invalid;

      final slotId = r.slotId;
      if (slotId != null) {
        if (!slotIds.contains(slotId)) throw _invalid;
        // One mark per class per day.
        if (!classDays.add('$slotId|${toDateKey(r.date)}')) throw _invalid;
      }
    }
  }

  Object? _decode(String json) {
    try {
      return jsonDecode(json);
    } on FormatException {
      throw _invalid;
    }
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! List) throw _invalid;

    final result = <Map<String, dynamic>>[];
    for (final item in value) {
      if (item is! Map<String, dynamic>) throw _invalid;
      result.add(item);
    }
    return result;
  }

  String _string(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String) throw _invalid;
    return value;
  }

  int _int(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! int) throw _invalid;
    return value;
  }

  Subject _subject(Map<String, dynamic> item) {
    final percent = _int(item, 'requiredPercent');
    final name = SubjectValidator.validate(
      name: _string(item, 'name'),
      requiredPercent: percent,
    );
    return Subject(
      id: _string(item, 'id'),
      name: name,
      requiredPercent: percent,
    );
  }

  TimetableSlot _slot(Map<String, dynamic> item) {
    final weekday = _int(item, 'weekday');
    final start = _int(item, 'startMinutes');
    final end = _int(item, 'endMinutes');
    SlotValidator.validate(
      weekday: weekday,
      startMinutes: start,
      endMinutes: end,
    );
    return TimetableSlot(
      id: _string(item, 'id'),
      subjectId: _string(item, 'subjectId'),
      weekday: weekday,
      startMinutes: start,
      endMinutes: end,
    );
  }

  AttendanceRecord _record(Map<String, dynamic> item) {
    final dateKey = _string(item, 'date');
    final date = fromDateKey(dateKey);
    // Rejects dates that don't exist, like 2026-13-45.
    if (toDateKey(date) != dateKey) throw _invalid;

    final rawSlotId = item['slotId'];
    if (rawSlotId != null && rawSlotId is! String) throw _invalid;

    return AttendanceRecord(
      id: _string(item, 'id'),
      subjectId: _string(item, 'subjectId'),
      slotId: rawSlotId as String?,
      date: date,
      status: AttendanceStatus.values.byName(_string(item, 'status')),
    );
  }
}

class _Backup {
  const _Backup(this.subjects, this.slots, this.records);

  final List<Subject> subjects;
  final List<TimetableSlot> slots;
  final List<AttendanceRecord> records;
}