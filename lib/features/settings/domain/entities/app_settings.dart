import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

class AppSettings extends Equatable {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.defaultTargetPercent = 75,
  });

  final AppThemeMode themeMode;

  /// The attendance target a new subject starts with.
  final int defaultTargetPercent;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    int? defaultTargetPercent,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultTargetPercent: defaultTargetPercent ?? this.defaultTargetPercent,
    );
  }

  @override
  List<Object?> get props => [themeMode, defaultTargetPercent];
}