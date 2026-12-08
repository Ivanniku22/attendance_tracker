import 'package:uuid/uuid.dart';

import '../entities/timetable_slot.dart';
import '../repositories/timetable_repository.dart';
import '../validators/slot_validator.dart';

class AddSlot {
  const AddSlot(this._repository);

  final TimetableRepository _repository;

  Future<void> call({
    required String subjectId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
  }) async {
    SlotValidator.validate(
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );

    await _repository.addSlot(
      TimetableSlot(
        id: const Uuid().v4(),
        subjectId: subjectId,
        weekday: weekday,
        startMinutes: startMinutes,
        endMinutes: endMinutes,
      ),
    );
  }
}