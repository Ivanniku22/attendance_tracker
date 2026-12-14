import 'package:uuid/uuid.dart';

import '../../../../core/errors/validation_exception.dart';
import '../../../../core/utils/day_utils.dart';
import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';
import '../rules/edit_window.dart';

class MarkAttendance {
  const MarkAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<void> call({
    required String subjectId,
    required String slotId,
    required DateTime date,
    required AttendanceStatus status,
  }) async {
    final day = dateOnly(date);

    if (!EditWindow.canEdit(day, today: DateTime.now())) {
      throw const ValidationException(
        'You can only change attendance for the current week',
      );
    }

    final existing = await _repository.findRecord(slotId: slotId, date: day);

    if (existing != null) {
      await _repository.saveRecord(existing.copyWith(status: status));
      return;
    }

    await _repository.saveRecord(
      AttendanceRecord(
        id: const Uuid().v4(),
        subjectId: subjectId,
        slotId: slotId,
        date: day,
        status: status,
      ),
    );
  }
}