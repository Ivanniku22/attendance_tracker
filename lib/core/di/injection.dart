import 'package:get_it/get_it.dart';

import '../../features/subjects/data/repositories/in_memory_subject_repository.dart';
import '../../features/subjects/domain/repositories/subject_repository.dart';
import '../../features/subjects/domain/usecases/add_subject.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/update_subject.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/subjects/presentation/bloc/subjects_bloc.dart';

final GetIt sl = GetIt.instance;

void setupDependencies() {
  // Repositories
  sl.registerLazySingleton<SubjectRepository>(
        () => InMemorySubjectRepository(),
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