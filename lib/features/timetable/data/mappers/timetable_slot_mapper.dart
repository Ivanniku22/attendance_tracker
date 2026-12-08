import '../../../../core/database/app_database.dart';
import '../../domain/entities/timetable_slot.dart';

extension TimetableSlotRowMapper on TimetableSlotRow {
  TimetableSlot toEntity() {
    return TimetableSlot(
      id: id,
      subjectId: subjectId,
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );
  }
}

extension TimetableSlotMapper on TimetableSlot {
  TimetableSlotsTableCompanion toCompanion() {
    return TimetableSlotsTableCompanion.insert(
      id: id,
      subjectId: subjectId,
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );
  }
}