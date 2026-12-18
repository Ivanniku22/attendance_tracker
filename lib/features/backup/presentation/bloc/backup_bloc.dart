import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/validation_exception.dart';
import '../../../../core/utils/day_utils.dart';
import '../../../../core/utils/user_message.dart';
import '../../domain/usecases/export_backup.dart';
import '../../domain/usecases/import_backup.dart';
import 'backup_event.dart';
import 'backup_state.dart';

class BackupBloc extends Bloc<BackupEvent, BackupState> {
  BackupBloc({
    required ExportBackup exportBackup,
    required ImportBackup importBackup,
  })  : _exportBackup = exportBackup,
        _importBackup = importBackup,
        super(const BackupIdle()) {
    on<BackupExportRequested>(_onExport);
    on<BackupImportRequested>(_onImport);
  }

  final ExportBackup _exportBackup;
  final ImportBackup _importBackup;

  Future<void> _onExport(
      BackupExportRequested event,
      Emitter<BackupState> emit,
      ) async {
    if (state is BackupWorking) return;
    emit(const BackupWorking());

    try {
      final json = await _exportBackup();
      emit(
        BackupExportReady(
          json: json,
          fileName: 'bunkd-backup-${toDateKey(DateTime.now())}.json',
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        BackupFailed(
          UserMessage('Could not create the backup. Please try again.'),
        ),
      );
    }
  }

  Future<void> _onImport(
      BackupImportRequested event,
      Emitter<BackupState> emit,
      ) async {
    if (state is BackupWorking) return;
    emit(const BackupWorking());

    try {
      await _importBackup(event.json);
      emit(BackupImportDone(UserMessage('Backup restored', isError: false)));
    } on ValidationException catch (e) {
      emit(BackupFailed(UserMessage(e.message)));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        BackupFailed(
          UserMessage(
            'Could not restore the backup. Your data was not changed.',
          ),
        ),
      );
    }
  }
}