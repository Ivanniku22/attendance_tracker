import 'package:get_it/get_it.dart';

import '../../features/attendance/data/repositories/drift_attendance_repository.dart';
import '../../features/attendance/domain/repositories/attendance_repository.dart';
import '../../features/attendance/domain/usecases/clear_attendance.dart';
import '../../features/attendance/domain/usecases/mark_attendance.dart';
import '../../features/attendance/domain/usecases/watch_attendance.dart';
import '../../features/backup/data/repositories/drift_backup_repository.dart';
import '../../features/backup/domain/repositories/backup_repository.dart';
import '../../features/backup/domain/usecases/export_backup.dart';
import '../../features/backup/domain/usecases/import_backup.dart';
import '../../features/backup/presentation/bloc/backup_bloc.dart';
import '../../features/calendar/presentation/bloc/calendar_bloc.dart';
import '../../features/settings/data/repositories/prefs_settings_repository.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/save_settings.dart';
import '../../features/settings/domain/usecases/watch_settings.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/subjects/data/repositories/drift_subject_repository.dart';
import '../../features/subjects/domain/repositories/subject_repository.dart';
import '../../features/subjects/domain/usecases/add_subject.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/update_subject.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/subjects/presentation/bloc/subjects_bloc.dart';
import '../../features/timetable/data/repositories/drift_timetable_repository.dart';
import '../../features/timetable/domain/repositories/timetable_repository.dart';
import '../../features/timetable/domain/usecases/add_slot.dart';
import '../../features/timetable/domain/usecases/delete_slot.dart';
import '../../features/timetable/domain/usecases/update_slot.dart';
import '../../features/timetable/domain/usecases/watch_slots.dart';
import '../../features/timetable/presentation/bloc/timetable_bloc.dart';
import '../../features/today/presentation/bloc/today_bloc.dart';
import '../database/app_database.dart';

final GetIt sl = GetIt.instance;

void setupDependencies() {
  // The database: one shared copy for the whole app
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // Storage keepers
  sl.registerLazySingleton<SubjectRepository>(
        () => DriftSubjectRepository(sl()),
  );
  sl.registerLazySingleton<TimetableRepository>(
        () => DriftTimetableRepository(sl()),
  );
  sl.registerLazySingleton<AttendanceRepository>(
        () => DriftAttendanceRepository(sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
        () => PrefsSettingsRepository(),
  );
  sl.registerLazySingleton<BackupRepository>(
        () => DriftBackupRepository(sl()),
  );

  // Subjects
  sl.registerLazySingleton(() => WatchSubjects(sl()));
  sl.registerLazySingleton(() => AddSubject(sl()));
  sl.registerLazySingleton(() => UpdateSubject(sl()));
  sl.registerLazySingleton(() => DeleteSubject(sl()));

  // Timetable
  sl.registerLazySingleton(() => WatchSlots(sl()));
  sl.registerLazySingleton(() => AddSlot(sl()));
  sl.registerLazySingleton(() => UpdateSlot(sl()));
  sl.registerLazySingleton(() => DeleteSlot(sl()));

  // Attendance
  sl.registerLazySingleton(() => WatchAttendance(sl()));
  sl.registerLazySingleton(() => MarkAttendance(sl()));
  sl.registerLazySingleton(() => ClearAttendance(sl()));

  // Settings
  sl.registerLazySingleton(() => WatchSettings(sl()));
  sl.registerLazySingleton(() => SaveSettings(sl()));

  //Backup
  sl.registerLazySingleton(() => ExportBackup(sl()));
  sl.registerLazySingleton(() => ImportBackup(sl()));

  // Waiters (Blocs)
  sl.registerFactory(
        () => SubjectsBloc(
      watchSubjects: sl(),
      addSubject: sl(),
      updateSubject: sl(),
      deleteSubject: sl(),
    ),
  );
  sl.registerFactory(
        () => TimetableBloc(
      watchSlots: sl(),
      watchSubjects: sl(),
      addSlot: sl(),
      updateSlot: sl(),
      deleteSlot: sl(),
    ),
  );
  sl.registerFactory(
        () => TodayBloc(
      watchSlots: sl(),
      watchSubjects: sl(),
      watchAttendance: sl(),
      markAttendance: sl(),
      clearAttendance: sl(),
    ),
  );
  sl.registerFactory(
        () => CalendarBloc(
      watchAttendance: sl(),
      watchSubjects: sl(),
      watchSlots: sl(),
    ),
  );
  sl.registerFactory(
        () => SettingsBloc(
      watchSettings: sl(),
      saveSettings: sl(),
    ),
  );
  sl.registerFactory(
        () => BackupBloc(
      exportBackup: sl(),
      importBackup: sl(),
    ),
  );
}