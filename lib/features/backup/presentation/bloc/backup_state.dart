import 'package:equatable/equatable.dart';

import '../../../../core/utils/user_message.dart';

sealed class BackupState extends Equatable {
  const BackupState();

  @override
  List<Object?> get props => [];
}

/// Nothing is happening.
class BackupIdle extends BackupState {
  const BackupIdle();
}

/// An export or a restore is in progress.
class BackupWorking extends BackupState {
  const BackupWorking();
}

/// The backup text is ready. The page opens the share sheet with it.
class BackupExportReady extends BackupState {
  const BackupExportReady({required this.json, required this.fileName});

  final String json;
  final String fileName;

  @override
  List<Object?> get props => [json, fileName];
}

/// The restore worked. The page shows the message.
class BackupImportDone extends BackupState {
  const BackupImportDone(this.message);

  final UserMessage message;

  @override
  List<Object?> get props => [message];
}

/// Something went wrong, or the file was refused. The page shows the message.
class BackupFailed extends BackupState {
  const BackupFailed(this.message);

  final UserMessage message;

  @override
  List<Object?> get props => [message];
}