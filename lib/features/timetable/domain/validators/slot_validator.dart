import 'package:attendance_tracker/core/errors/validation_exception.dart';

class SlotValidator {
  SlotValidator._();

  /// Checks the rules. Throws a [ValidationException] if something is wrong.
  static void validate({
    required int weekday,
    required int startMinutes,
    required int endMinutes,
  }) {
    if (weekday < 1 || weekday > 7) {
      throw const ValidationException('Please pick a day of the week');
    }
    if (startMinutes < 0 || endMinutes > 1439) {
      throw const ValidationException('Times must be within one day');
    }
    if (endMinutes <= startMinutes) {
      throw const ValidationException('A class must end after it starts');
    }
  }
}