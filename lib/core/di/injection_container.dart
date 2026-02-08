import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/secure_notes/data/datasources/secure_notes_local_datasource.dart';
import '../../features/secure_notes/data/repositories/secure_notes_repository_impl.dart';
import '../../features/secure_notes/domain/repositories/secure_notes_repository.dart';
import '../../features/secure_notes/domain/usecases/note_usecases.dart';
import '../../features/secure_notes/presentation/bloc/secure_notes_bloc.dart';
import '../services/biometric_auth_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ============ Features - Secure Notes ============

  // Bloc
  sl.registerFactory(
    () => SecureNotesBloc(
      getAllNotes: sl(),
      createNote: sl(),
      updateNote: sl(),
      deleteNote: sl(),
      searchNotes: sl(),
      getNotesByCategory: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetAllNotes(sl()));
  sl.registerLazySingleton(() => CreateNote(sl()));
  sl.registerLazySingleton(() => UpdateNote(sl()));
  sl.registerLazySingleton(() => DeleteNote(sl()));
  sl.registerLazySingleton(() => SearchNotes(sl()));
  sl.registerLazySingleton(() => GetNotesByCategory(sl()));

  // Repository
  sl.registerLazySingleton<SecureNotesRepository>(
    () => SecureNotesRepositoryImpl(sl()),
  );

  // Data sources
  sl.registerLazySingleton(() => SecureNotesLocalDataSource(sl()));

  // ============ Core ============

  // Services
  sl.registerLazySingleton(() => BiometricAuthService());

  // External
  sl.registerLazySingleton(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
  );
}
