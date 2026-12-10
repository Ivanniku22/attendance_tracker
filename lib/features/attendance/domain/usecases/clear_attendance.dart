import '../repositories/attendance_repository.dart';

class ClearAttendance {
  const ClearAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<void> call(String recordId) => _repository.deleteRecord(recordId);
}