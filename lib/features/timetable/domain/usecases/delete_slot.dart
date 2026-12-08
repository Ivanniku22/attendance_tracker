import '../repositories/timetable_repository.dart';

class DeleteSlot {
  const DeleteSlot(this._repository);

  final TimetableRepository _repository;

  Future<void> call(String id) => _repository.deleteSlot(id);
}