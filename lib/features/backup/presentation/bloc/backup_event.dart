import 'package:equatable/equatable.dart';

sealed class BackupEvent extends Equatable {
  const BackupEvent();

  @override
  List<Object?> get props => [];
}

class BackupExportRequested extends BackupEvent {
  const BackupExportRequested();
}

class BackupImportRequested extends BackupEvent {
  const BackupImportRequested(this.json);

  /// The text of the backup file the user picked.
  final String json;

  @override
  List<Object?> get props => [json];
}