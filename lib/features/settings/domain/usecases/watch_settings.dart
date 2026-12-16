import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class WatchSettings {
  const WatchSettings(this._repository);

  final SettingsRepository _repository;

  Stream<AppSettings> call() => _repository.watchSettings();
}