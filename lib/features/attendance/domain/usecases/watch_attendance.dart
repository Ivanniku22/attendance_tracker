import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';

class WatchAttendance {
  const WatchAttendance(this._repository);

  final AttendanceRepository _repository;

  Stream<List<AttendanceRecord>> call() => _repository.watchRecords();
}