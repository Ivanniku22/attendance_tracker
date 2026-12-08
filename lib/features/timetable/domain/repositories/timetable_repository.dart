import '../entities/timetable_slot.dart';

abstract class TimetableRepository {
  Stream<List<TimetableSlot>> watchSlots();
  Future<void> addSlot(TimetableSlot slot);
  Future<void> updateSlot(TimetableSlot slot);
  Future<void> deleteSlot(String id);
}