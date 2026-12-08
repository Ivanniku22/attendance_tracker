import 'package:get_it/get_it.dart';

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

  // Kitchen tasks: subjects
  sl.registerLazySingleton(() => WatchSubjects(sl()));
  sl.registerLazySingleton(() => AddSubject(sl()));
  sl.registerLazySingleton(() => UpdateSubject(sl()));
  sl.registerLazySingleton(() => DeleteSubject(sl()));

  // Kitchen tasks: timetable
  sl.registerLazySingleton(() => WatchSlots(sl()));
  sl.registerLazySingleton(() => AddSlot(sl()));
  sl.registerLazySingleton(() => UpdateSlot(sl()));
  sl.registerLazySingleton(() => DeleteSlot(sl()));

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
}