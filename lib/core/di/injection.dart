import 'package:get_it/get_it.dart';
import '../../features/subjects/data/repositories/drift_subject_repository.dart';
import '../../features/subjects/domain/repositories/subject_repository.dart';
import '../../features/subjects/domain/usecases/add_subject.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/update_subject.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/subjects/presentation/bloc/subjects_bloc.dart';
import '../database/app_database.dart';

final GetIt sl = GetIt.instance;

void setupDependencies() {
  // The database: one shared copy for the whole app
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // Repositories
  sl.registerLazySingleton<SubjectRepository>(
        () => DriftSubjectRepository(sl()),
  );
  // Use cases
  sl.registerLazySingleton(() => WatchSubjects(sl()));
  sl.registerLazySingleton(() => AddSubject(sl()));
  sl.registerLazySingleton(() => UpdateSubject(sl()));
  sl.registerLazySingleton(() => DeleteSubject(sl()));

  // Blocs
  sl.registerFactory(
        () => SubjectsBloc(
      watchSubjects: sl(),
      addSubject: sl(),
      updateSubject: sl(),
      deleteSubject: sl(),
    ),
  );
}