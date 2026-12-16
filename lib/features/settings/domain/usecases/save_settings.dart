import '../../../../core/errors/validation_exception.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class SaveSettings {
  const SaveSettings(this._repository);

  final SettingsRepository _repository;

  Future<void> call(AppSettings settings) async {
    final target = settings.defaultTargetPercent;

    if (target < 1 || target > 99) {
      throw const ValidationException(
        'Default target must be between 1 and 99',
      );
    }

    await _repository.saveSettings(settings);
  }
}