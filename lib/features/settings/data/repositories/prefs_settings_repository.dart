import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const _themeKey = 'settings.themeMode';
  static const _targetKey = 'settings.defaultTargetPercent';

  final SharedPreferencesAsync _prefs;

  // Remembers the latest settings and hands them to anyone who starts listening.
  final _subject = BehaviorSubject<AppSettings>();
  bool _loadStarted = false;

  Future<void> _ensureLoaded() async {
    if (_loadStarted) return;
    _loadStarted = true;

    try {
      _subject.add(await _read());
    } catch (error, stackTrace) {
      _loadStarted = false;
      _subject.addError(error, stackTrace);
    }
  }

  Future<AppSettings> _read() async {
    const defaults = AppSettings();

    final themeName = await _prefs.getString(_themeKey);
    final target = await _prefs.getInt(_targetKey);

    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere(
            (mode) => mode.name == themeName,
        orElse: () => defaults.themeMode,
      ),
      defaultTargetPercent:
      (target ?? defaults.defaultTargetPercent).clamp(1, 99).toInt(),
    );
  }

  @override
  Stream<AppSettings> watchSettings() {
    _ensureLoaded();
    return _subject.stream;
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_themeKey, settings.themeMode.name);
    await _prefs.setInt(_targetKey, settings.defaultTargetPercent);
    _subject.add(settings);
  }
}