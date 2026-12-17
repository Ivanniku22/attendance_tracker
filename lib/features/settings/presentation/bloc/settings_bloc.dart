import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/validation_exception.dart';
import '../../../../core/utils/user_message.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/save_settings.dart';
import '../../domain/usecases/watch_settings.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({
    required WatchSettings watchSettings,
    required SaveSettings saveSettings,
  })  : _watchSettings = watchSettings,
        _saveSettings = saveSettings,
        super(const SettingsLoading()) {
    on<SettingsStarted>(_onStarted);
    on<ThemeModeChanged>(_onThemeChanged);
    on<DefaultTargetChanged>(_onTargetChanged);
  }

  final WatchSettings _watchSettings;
  final SaveSettings _saveSettings;

  Future<void> _onStarted(
      SettingsStarted event,
      Emitter<SettingsState> emit,
      ) async {
    await emit.forEach<AppSettings>(
      _watchSettings(),
      onData: (settings) => SettingsLoaded(settings),
      onError: (error, stackTrace) =>
      const SettingsFailure('Could not load your settings'),
    );
  }

  Future<void> _onThemeChanged(
      ThemeModeChanged event,
      Emitter<SettingsState> emit,
      ) async {
    final current = state;
    if (current is! SettingsLoaded) return;

    await _save(emit, current.settings.copyWith(themeMode: event.mode));
  }

  Future<void> _onTargetChanged(
      DefaultTargetChanged event,
      Emitter<SettingsState> emit,
      ) async {
    final current = state;
    if (current is! SettingsLoaded) return;

    await _save(
      emit,
      current.settings.copyWith(defaultTargetPercent: event.percent),
    );
  }

  /// Saves the settings and turns any failure into a message for the screen.
  Future<void> _save(Emitter<SettingsState> emit, AppSettings settings) async {
    try {
      await _saveSettings(settings);
    } on ValidationException catch (e) {
      _emitError(emit, e.message);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      _emitError(emit, 'Could not save your settings. Please try again.');
    }
  }

  void _emitError(Emitter<SettingsState> emit, String message) {
    final current = state;
    if (current is SettingsLoaded) {
      emit(SettingsLoaded(current.settings, feedback: UserMessage(message)));
    }
  }
}