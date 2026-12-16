import '../entities/app_settings.dart';

abstract class SettingsRepository {
  /// The current settings, and again whenever they change.
  /// If nothing has been saved yet, this gives the defaults.
  Stream<AppSettings> watchSettings();

  Future<void> saveSettings(AppSettings settings);
}