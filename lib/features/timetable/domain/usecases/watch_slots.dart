import '../entities/timetable_slot.dart';
import '../repositories/timetable_repository.dart';

class WatchSlots {
  const WatchSlots(this._repository);

  final TimetableRepository _repository;

  Stream<List<TimetableSlot>> call() {
    return _repository.watchSlots().map((slots) {
      final sorted = List.of(slots)
        ..sort((a, b) {
          final byDay = a.weekday.compareTo(b.weekday);
          if (byDay != 0) return byDay;
          return a.startMinutes.compareTo(b.startMinutes);
        });
      return sorted;
    });
  }
}