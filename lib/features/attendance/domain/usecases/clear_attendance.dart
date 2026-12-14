import '../../../../core/errors/validation_exception.dart';
import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';
import '../rules/edit_window.dart';

class ClearAttendance {
  const ClearAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(AttendanceRecord record) async {
    if (!EditWindow.canEdit(record.date, today: DateTime.now())) {
      throw const ValidationException(
        'You can only change attendance for the current week',
      );
    }

    await _repository.deleteRecord(record.id);
  }
}