import '../entities/timetable_slot.dart';
import '../repositories/timetable_repository.dart';
import '../validators/slot_validator.dart';

class UpdateSlot {
  const UpdateSlot(this._repository);

  final TimetableRepository _repository;

  Future<void> call(TimetableSlot slot) async {
    SlotValidator.validate(
      weekday: slot.weekday,
      startMinutes: slot.startMinutes,
      endMinutes: slot.endMinutes,
    );

    await _repository.updateSlot(slot);
  }
}