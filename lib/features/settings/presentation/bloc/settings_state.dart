import 'package:equatable/equatable.dart';

import '../../../../core/utils/user_message.dart';
import '../../domain/entities/app_settings.dart';

sealed class SettingsState extends Equatable {
  const SettingsState();

  /// The settings to use right now: the loaded ones, or the defaults while
  /// they are still loading. This lets the app always have a theme to show.
  AppSettings get current {
    final state = this;
    return state is SettingsLoaded ? state.settings : const AppSettings();
  }

  @override
  List<Object?> get props => [];
}

class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

class SettingsLoaded extends SettingsState {
  const SettingsLoaded(this.settings, {this.feedback});

  final AppSettings settings;
  final UserMessage? feedback;

  @override
  List<Object?> get props => [settings, feedback];
}

class SettingsFailure extends SettingsState {
  const SettingsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}