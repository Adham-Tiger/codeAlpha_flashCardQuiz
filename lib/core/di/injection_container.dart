import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/flashcards/data/datasources/flashcard_local_data_source.dart';
import '../../features/flashcards/data/repositories/flashcard_repository_impl.dart';
import '../../features/flashcards/domain/repositories/flashcard_repository.dart';
import '../../features/flashcards/domain/usecases/add_flashcard.dart';
import '../../features/flashcards/domain/usecases/delete_flashcard.dart';
import '../../features/flashcards/domain/usecases/get_flashcards.dart';
import '../../features/flashcards/domain/usecases/update_flashcard.dart';
import '../../features/flashcards/presentation/bloc/flashcard_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencyInjection() async {
  // 1. External Dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // 2. Data Sources
  sl.registerLazySingleton<FlashcardLocalDataSource>(
    () => FlashcardLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // 3. Repositories
  sl.registerLazySingleton<FlashcardRepository>(
    () => FlashcardRepositoryImpl(localDataSource: sl()),
  );

  // 4. Use Cases
  sl.registerLazySingleton(() => GetFlashcardsUseCase(sl()));
  sl.registerLazySingleton(() => AddFlashcardUseCase(sl()));
  sl.registerLazySingleton(() => UpdateFlashcardUseCase(sl()));
  sl.registerLazySingleton(() => DeleteFlashcardUseCase(sl()));

  // 5. BLoC
  sl.registerFactory(
    () => FlashcardBloc(
      getFlashcardsUseCase: sl(),
      addFlashcardUseCase: sl(),
      updateFlashcardUseCase: sl(),
      deleteFlashcardUseCase: sl(),
    ),
  );
}
