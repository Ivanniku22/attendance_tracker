import 'package:attendance_tracker/core/errors/validation_exception.dart';

class SubjectValidator {
  SubjectValidator._();

  static String validate({
    required String name,
    required int requiredPercent,
  }) {
    final trimmed = name.trim();

    if (trimmed.isEmpty) {
      throw const ValidationException("Subject name can't be empty");
    }
    if (requiredPercent < 1 || requiredPercent > 99) {
      throw const ValidationException(
        'Required percentage must be between 1 and 99',
      );
    }

    return trimmed;
  }
}