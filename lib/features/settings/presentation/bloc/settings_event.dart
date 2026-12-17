import 'package:equatable/equatable.dart';

import '../../domain/entities/app_settings.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

class ThemeModeChanged extends SettingsEvent {
  const ThemeModeChanged(this.mode);

  final AppThemeMode mode;

  @override
  List<Object?> get props => [mode];
}

class DefaultTargetChanged extends SettingsEvent {
  const DefaultTargetChanged(this.percent);

  final int percent;

  @override
  List<Object?> get props => [percent];
}